# Module 01 — Advanced Security & Compliance (DevSecOps)

> **Duration:** 90 minutes  
> **Pillars covered:** SAST · DAST · Dependency Scanning · Container Scanning · API Fuzz Testing · Vulnerability Dashboard · Secret Detection · Compliance Frameworks

---

## The Pain (Start Here)

A team ships a Node.js application. Two months after launch, a security researcher reports a critical SQL injection vulnerability. Investigation reveals:

- The vulnerable code was introduced in commit `3f9a2b1` — **47 days ago**
- It passed code review because no reviewer knew the security implications
- It was not caught in CI because CI only ran unit tests
- The security team had no visibility into the codebase at all

**Cost:** 47 days of exposure. Emergency patch. Customer notification. Potential regulatory fine.

### Root Cause

Security was a **separate silo** from development. Developers shipped code. Security scanned it weeks later. The gap between "code written" and "vulnerability detected" was measured in days or weeks, not seconds.

This is the **shift-left security** problem.

---

## The Mechanism: How GitLab DevSecOps Works

GitLab integrates security scanners **directly into the CI/CD pipeline** as jobs. Every merge request triggers scans. Results are reported inline in the MR before merge. The gap between "code written" and "vulnerability detected" becomes **minutes**.

```
Developer pushes code
        │
        ▼
  CI Pipeline triggers
        │
   ┌────┴────────────────────────────────────┐
   │  Security Jobs (parallel)               │
   │                                         │
   │  gl-sast-report.json    ← SAST job      │
   │  gl-dependency-scan.json ← Dep Scan job │
   │  gl-container-scan.json  ← Container job│
   │  gl-dast-report.json    ← DAST job      │
   │  gl-secret-detect.json  ← Secret job    │
   └────────────────────────────────────────-┘
        │
        ▼
  GitLab Security Parser ingests reports
        │
        ▼
  Vulnerability DB updated
        │
        ▼
  MR Security Widget shows findings inline
        │
        ▼
  Vulnerability Dashboard aggregated across all projects
```

The scanners output a **standardized JSON report format**. GitLab reads any compliant report — you can plug in third-party scanners too.

---

## Section 1.1 — SAST (Static Application Security Testing)

### What it is
SAST analyzes **source code without running it**. It looks for patterns that indicate vulnerabilities: SQL string concatenation, `eval()` with user input, hardcoded secrets in source, unsafe deserialization.

### How it works internally
GitLab SAST uses language-specific analyzers (Semgrep, Bandit for Python, ESLint security plugins for JS, etc.). Each analyzer:
1. Parses source code into an AST (Abstract Syntax Tree)
2. Runs rule-based pattern matching on the AST
3. Emits findings to `gl-sast-report.json`

**Lab 1.1 — Enable SAST**

```yaml
# .gitlab-ci.yml — add to your existing file

include:
  - template: Security/SAST.gitlab-ci.yml

variables:
  SAST_EXCLUDED_PATHS: "spec, test, tests, tmp"
  SAST_ANALYZER_IMAGE_TAG: "latest"

stages:
  - test
  - security    # add this stage
```

Commit and push. Watch the pipeline:
```bash
git add .gitlab-ci.yml
git commit -m "feat: enable SAST scanning"
git push origin main
```

**What to observe:**
1. Navigate to **Build → Pipelines** — find the new security job
2. Click the SAST job → review the log
3. Navigate to **Secure → Vulnerability Report** — vulnerabilities now appear

**Prediction question:** SAST on a 50,000-line codebase runs in 4 minutes today. Your team adds a new microservice (5,000 lines). Will SAST take longer? Why or why not?

---

## Section 1.2 — Dependency Scanning

### The Pain
Your code is clean. But you use 200 npm packages. Each package has its own dependency tree. One of those transitive dependencies has a CVE published yesterday. You have no idea.

### Mechanism
Dependency Scanning reads your **lock files** (`package-lock.json`, `Pipfile.lock`, `Gemfile.lock`, `pom.xml`, etc.) and cross-references every package version against the **GitLab Advisory Database** (synced from NVD, OSV, GitHub Advisory Database).

```
package-lock.json
      │
      ▼
  Parse all (name, version) tuples including transitive deps
      │
      ▼
  Query GitLab Advisory DB: "Is version X of package Y vulnerable?"
      │
      ▼
  For each match: record CVE ID, severity, fixed version
      │
      ▼
  Emit gl-dependency-scanning-report.json
```

**Lab 1.2 — Enable Dependency Scanning**

```yaml
# Add to .gitlab-ci.yml

include:
  - template: Security/SAST.gitlab-ci.yml
  - template: Security/Dependency-Scanning.gitlab-ci.yml

variables:
  DS_EXCLUDED_PATHS: "spec, test"
```

After the pipeline runs:
1. Go to **Secure → Vulnerability Report**
2. Filter by **Type: Dependency Scanning**
3. Click a finding → observe: CVE ID, affected package, fixed version, severity score

**Trade-off:** Dependency Scanning can only find **known** vulnerabilities. A zero-day in a dependency will not be caught until a CVE is published and the advisory database is updated. Detection lag from CVE publish to GitLab advisory update is typically < 24 hours for critical CVEs.

---

## Section 1.3 — Container Scanning

### The Pain
You built your application on `node:16`. Node 16 is EOL. The base image has 47 OS-level CVEs. Your Dependency Scanning found zero issues — because it only scanned your `package.json`, not the OS packages inside the container.

### Mechanism
Container Scanning pulls your built Docker image and uses **Trivy** (default) or Grype to scan:
1. OS packages (apt/yum layer)
2. Language package managers embedded in the image
3. Known malware signatures

```
Your Docker image (e.g., registry.gitlab.com/you/app:latest)
      │
      ▼
  Trivy pulls image manifest → iterates layers
      │
      ▼
  Extracts installed packages from each layer (dpkg, rpm, apk)
      │
      ▼
  Cross-references against CVE databases
      │
      ▼
  gl-container-scanning-report.json
```

**Lab 1.3 — Enable Container Scanning**

```yaml
# .gitlab-ci.yml — requires a build job that produces a Docker image first

stages:
  - build
  - test
  - security

build:
  stage: build
  image: docker:24
  services:
    - docker:24-dind
  variables:
    IMAGE_TAG: $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA
  script:
    - docker login -u $CI_REGISTRY_USER -p $CI_REGISTRY_PASSWORD $CI_REGISTRY
    - docker build -t $IMAGE_TAG .
    - docker push $IMAGE_TAG

include:
  - template: Security/SAST.gitlab-ci.yml
  - template: Security/Dependency-Scanning.gitlab-ci.yml
  - template: Security/Container-Scanning.gitlab-ci.yml

container_scanning:
  variables:
    CS_IMAGE: $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA
```

**Failure mode:** Container Scanning requires the image to be **pushed to a registry** before the scan job runs. If your build job fails or the push fails, the scan job will fail with `image not found`. Always check build job logs first.

---

## Section 1.4 — DAST (Dynamic Application Security Testing)

### The Pain
SAST finds code patterns. It cannot find vulnerabilities that only manifest at runtime — like a session fixation attack that requires a live HTTP exchange, or a CSRF vulnerability that depends on cookie behavior.

### SAST vs DAST — The Core Difference

| | SAST | DAST |
|---|---|---|
| Analyzes | Source code (static) | Running application (dynamic) |
| Requires | Source access | A deployed/running URL |
| Finds | Code-level patterns | Runtime behavior |
| False positives | Higher | Lower |
| When in pipeline | Early (on MR) | Later (after deploy to review env) |

### Mechanism
DAST sends real HTTP requests to a **live running instance** of your application. The default tool is **OWASP ZAP**. It performs:
1. Spider/crawl — discover all endpoints
2. Active scan — inject payloads (XSS vectors, SQLi, path traversal, etc.)
3. Passive scan — analyze responses for information leakage, misconfigured headers

**Lab 1.4 — Enable DAST**

```yaml
# .gitlab-ci.yml — DAST requires a running application URL

include:
  - template: Security/DAST.gitlab-ci.yml

variables:
  DAST_WEBSITE: "https://your-review-app-url.com"
  DAST_FULL_SCAN_ENABLED: "false"   # Start with passive scan in training
  DAST_BROWSER_SCAN: "true"         # Use browser-based scan for SPAs

stages:
  - build
  - test
  - deploy
  - dast            # DAST runs after deploy
```

> **Training shortcut:** For the lab, use `DAST_WEBSITE: "http://testphp.vulnweb.com"` — a deliberately vulnerable test site maintained by OWASP ZAP team. Never run DAST against a site you don't own.

**Trade-off:** Full DAST scans can take 30–60 minutes. In a fast CI/CD pipeline, this is often too slow for every MR. Common pattern: passive scan on every MR, full scan nightly on main.

---

## Section 1.5 — Secret Detection

### The Pain
A developer commits a `.env` file containing an AWS access key. It is pushed to a public repository. GitHub notifies AWS. AWS suspends the account. This takes 4 minutes from push to suspension.

GitLab Secret Detection finds secrets **before or at** the point of push.

### Mechanism
Secret Detection uses **regex patterns and entropy analysis** to detect high-confidence secret formats in git diffs:
- AWS Access Key format: `AKIA[0-9A-Z]{16}`
- Private keys: `-----BEGIN RSA PRIVATE KEY-----`
- GitLab tokens: `glpat-[0-9a-zA-Z_-]{20}`
- Generic high-entropy strings in likely-secret context

**Lab 1.5 — Enable Secret Detection + Push Rules**

```yaml
# .gitlab-ci.yml

include:
  - template: Security/Secret-Detection.gitlab-ci.yml
```

**Also enable Pre-receive secret detection (Ultimate):**
1. Group → **Settings** → **Push Rules**
2. Enable **"Reject unverified users"** and **"Check whether the author is a GitLab user"**
3. Project → **Settings** → **Push Rules** → Enable **"Prevent pushing secret files"**

**Test it — create a fake secret:**
```bash
# Create a test file with a fake AWS key (format matches, but not a real key)
echo "AWS_ACCESS_KEY_ID=AKIAIOSFODNN7EXAMPLE" > .env.test
git add .env.test
git commit -m "test: secret detection"
git push
# Expected: pipeline flags SECRET_DETECTION finding
```

---

## Section 1.6 — API Fuzz Testing

### What it is
API Fuzz Testing sends malformed, unexpected, or boundary-violating inputs to your API endpoints and observes crashes, unexpected responses, and error conditions. It finds bugs that neither SAST nor DAST catches — race conditions, parser failures, integer overflows in business logic.

### Mechanism
GitLab uses **HAR files or OpenAPI/Swagger specs** to discover API endpoints, then generates fuzz payloads:
- Mutated valid inputs (change types, truncate values, inject nulls)
- Boundary values (MAX_INT, empty string, very long strings)
- Semantic violations (negative quantities, future expiry dates)

**Lab 1.6 — Enable API Fuzz Testing**

```yaml
# .gitlab-ci.yml

include:
  - template: Security/API-Fuzzing.gitlab-ci.yml

variables:
  FUZZAPI_PROFILE: "Quick-10"       # 10 tests per endpoint (fast for training)
  FUZZAPI_OPENAPI: "api/openapi.yml" # path to your OpenAPI spec
  FUZZAPI_TARGET_URL: "http://localhost:5000"
```

> **For the lab:** The sample project includes `api/openapi.yml`. The `FUZZAPI_TARGET_URL` should point to your review app URL.

---

## Section 1.7 — Vulnerability Dashboard & Triage

This is where all scanner outputs converge into **actionable security posture**.

### Navigating the Vulnerability Dashboard

1. **Project level:** Project → **Secure** → **Vulnerability Report**
   - Filter by severity, scanner type, status, activity
   - Each finding shows: CVE, affected component, description, remediation advice

2. **Group level:** Group → **Secure** → **Security Dashboard**
   - Aggregate view across all projects in the group
   - Trend charts: are you getting more or fewer vulnerabilities over time?
   - Letter grade (A–F) per project

### Lab 1.7 — Triage a Vulnerability

1. Open a **Critical** finding in your Vulnerability Report
2. Click **Create Issue** — GitLab creates a linked Issue pre-populated with the CVE details
3. Assign the issue to yourself, set **Due Date** to today + 24 hours
4. Click **Confirm** on the vulnerability → status changes from *Detected* to *Confirmed*
5. Find the **remediation advice** — note the fixed version
6. Update `package.json` with the fixed version
7. Push → pipeline re-runs → vulnerability status changes to *Resolved*

**The feedback loop you just exercised:**
```
Scanner detects → Developer triages → Issue created → 
Fix implemented → Pipeline confirms resolution → Dashboard updates
```

---

## Section 1.8 — Compliance Frameworks & Pipelines

### The Pain
Regulated industries (finance, healthcare, government) require evidence that:
- Every production deployment was approved by a human
- Security scans ran before deployment
- Code was reviewed by at least 2 people
- Audit trails exist for every change

Without a compliance framework, this evidence is assembled manually — error-prone and slow.

### Mechanism: Compliance Pipelines

A **Compliance Framework** in GitLab Ultimate allows a group owner to define a pipeline configuration that **cannot be overridden** by individual project maintainers.

```
Group Owner defines compliance pipeline (compliance-config.yml)
      │
      ▼
Framework applied to projects in the group
      │
      ▼
Any project pipeline now MUST include compliance jobs
      │
Even if project's .gitlab-ci.yml doesn't define them
```

**Lab 1.8 — Create a Compliance Framework**

```bash
# Step 1: Create compliance pipeline file in a dedicated project
# Create: compliance/compliance-pipeline.yml

stages:
  - pre-compliance
  - [project stages]   # injected between pre and post
  - post-compliance

require-sast:
  stage: pre-compliance
  image: alpine:latest
  script:
    - echo "Compliance check: SAST must be enabled"
    - |
      if ! grep -q "SAST" "$CI_CONFIG_PATH"; then
        echo "ERROR: SAST template not included"
        exit 1
      fi

require-approval-evidence:
  stage: post-compliance
  script:
    - echo "MR approved by: $GITLAB_USER_NAME at $(date)"
    - echo "Pipeline ID: $CI_PIPELINE_ID"
    - echo "Commit SHA: $CI_COMMIT_SHA"
  artifacts:
    reports:
      dotenv: compliance-evidence.env
```

```bash
# Step 2: Create the framework
# Group → Settings → Compliance → Frameworks → New Framework
# Name: "Security Baseline"
# Pipeline configuration: project-path/compliance-pipeline.yml@main
```

---

## Trade-offs Summary

| Scanner | What it catches | What it misses | Speed |
|---|---|---|---|
| SAST | Code patterns, hardcoded secrets | Runtime behavior, logic bugs | Fast (mins) |
| Dependency Scanning | Known CVEs in packages | Zero-days, custom vulnerabilities | Fast (mins) |
| Container Scanning | OS + runtime package CVEs | Application logic, configs | Medium (5-10 min) |
| DAST | Runtime vulnerabilities, misconfigs | Code-level issues, authenticated-only flows | Slow (20-60 min) |
| Secret Detection | Secret patterns in code | Secrets in environment variables, vaults | Fast (seconds) |
| API Fuzzing | Parser errors, boundary bugs | Business logic errors | Slow (variable) |

---

## Failure Modes — Know These Before the Lab

| Failure | Root cause | Fix |
|---|---|---|
| SAST job passes but no findings show in dashboard | Wrong stage order; SAST must run before `test` stage completes | Move SAST to `test` stage |
| Container Scanning: `no such image` | Build job did not push the image before scan runs | Add `needs: [build]` dependency |
| DAST finds nothing | Target URL is not publicly reachable from GitLab SaaS runners | Use GitLab Review Apps or a public staging URL |
| Dependency Scanning misses Python deps | No `Pipfile.lock` committed | Always commit lock files |
| Too many false positives from SAST | Default rules too broad | Use `.gitlab/vulnerability-dismissals.yml` to manage accepted risks |

---

## Exit Check — Answer Without Notes

1. **(L2)** What file format do all GitLab security scanners emit? Why does this matter for third-party scanners?
2. **(L3)** You add a new npm package today. Dependency Scanning passes with zero findings. Is your application free of vulnerability from that package? Under what condition could that answer be wrong?
3. **(L4)** DAST fails with a timeout error in your pipeline. Walk me through the three most likely root causes and how you'd distinguish between them.
