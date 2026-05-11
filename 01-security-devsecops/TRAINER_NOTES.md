# Trainer Notes — Module 01: Security & DevSecOps

> **Duration:** 90 minutes  
> **Pre-session action:** Read the solution at `solutions/01-security-devsecops/SOLUTION_NOTES.md` before delivering this module.  
> **Goal:** Every student has a pipeline with SAST + Dependency Scanning running and can see a vulnerability finding.

---

## Pre-Session Setup (Complete During Lunch Break Before This Session)

On your demo project (not a student's project), **pre-run the security pipeline** so you have findings to show. Students' pipelines take 5–10 minutes to run. If you wait for them, you'll be standing in silence. Your demo project shows the end state; students work toward it.

1. Copy `solutions/01-security-devsecops/.gitlab-ci.yml` to your demo fork
2. Commit and push it
3. Let the pipeline run fully before the session starts
4. Navigate to your project → **Secure → Vulnerability Report** — confirm you can see findings
5. Have this tab open and ready to show when you explain the mechanism

---

## Teaching the Pain Scenario (5 min)

Read the scenario aloud — or better, put it on a slide and give students 60 seconds to read it silently. Then ask:

*"Has anyone here discovered a vulnerability that was weeks or months old? What did the discovery feel like?"*

Wait for answers. Don't rush this. The more visceral the recognition, the better the lesson sticks.

**Key point to land before moving on:**
*"The gap between 'code written' and 'vulnerability detected' was 47 days. GitLab's goal is to make that gap minutes, not days. We do that by making security scanning part of the CI pipeline that already runs on every push."*

---

## Explaining the Mechanism (10 min)

Walk through the flow diagram. When you get to "GitLab Security Parser ingests reports," say:

*"This is the key architectural decision. Every scanner — SAST, Dependency Scanning, Container Scanning, DAST — outputs a JSON file in the same format. GitLab reads that JSON and puts the findings in the Vulnerability Report. This means if you have a third-party scanner like Snyk or Veracode, you can write a converter that outputs the same JSON format, and your findings from Snyk show up in GitLab's dashboard right alongside GitLab's own findings. You don't have to replace your existing tools — you just need to speak GitLab's report format."*

---

## Lab Navigation: Exact UI Paths

Students will ask "where is X?" many times in this module. Have these ready:

| What they're looking for | Exact path |
|---|---|
| Pipeline jobs | Project (left sidebar) → **Build** → **Pipelines** → click a pipeline → see job list |
| SAST job log | Pipeline → click the job named `semgrep-sast` or `nodejs-scan-sast` → scroll through log |
| Vulnerability Report | Project (left sidebar) → **Secure** → **Vulnerability Report** |
| Group Security Dashboard | Group (click group name in breadcrumb) → **Secure** → **Security Dashboard** |
| A specific vulnerability detail | Vulnerability Report → click vulnerability title |
| Create Issue from vulnerability | Vulnerability detail page → **Create Issue** button (right side) |

> **Important:** "Secure" is a left sidebar section label. It contains: Vulnerability Report, Dependency List, Audit events, etc. Students sometimes look for it in the top navigation — it's in the left sidebar.

---

## Lab-by-Lab Facilitation Notes

### Lab 1.1 — Enable SAST

**Before students start:** Say — *"You're going to edit your `.gitlab-ci.yml` file. You can do this two ways: in the GitLab web editor (Project → **Edit** → select the file) or locally in VS Code. Either works. For this lab, the web editor is fine."*

**The web editor path:** Project → **Code** → select `.gitlab-ci.yml` → **Edit** (blue button) → make changes → **Commit changes**

**What students are adding:**
```yaml
include:
  - template: Security/SAST.gitlab-ci.yml

variables:
  SAST_EXCLUDED_PATHS: "spec, test, tests, tmp"
  SAST_ANALYZER_IMAGE_TAG: "latest"

stages:
  - test
  - security
```

**After they push:** Walk them to **Build → Pipelines**. Show them the new pipeline starting. It will show a spinning orange icon. Say: *"Notice the security stage. SAST jobs appear there. It might take 1–2 minutes for the jobs to start — runners need to pull the scanner image first."*

**What success looks like in the SAST job log:**
```
Executing "step_script" stage of the job script
...
[INFO] [sast] Scanning for vulnerabilities
...
[INFO] [sast] Scanning complete. Creating gl-sast-report.json
...
Job succeeded
```

**What the SAST log should NOT show:**
- `ERROR: could not find analyzer` → wrong image tag or typo in template name
- `Job failed: runner timeout` → runner issue, not a code issue

**After the pipeline completes:** Navigate to **Secure → Vulnerability Report**. Students should see at least one finding:
- A SQL injection finding in `app/auth/login.js` (the `loginUser` function uses string concatenation to build a SQL query)
- Possibly a hardcoded credential warning for the JWT secret fallback

**If the Vulnerability Report is empty after the pipeline succeeded:**
- Check that the job produced an artifact: Pipeline → SAST job → **Artifacts** tab — should show `gl-sast-report.json`
- If the artifact doesn't exist, the YAML configuration is wrong (common: `include:` placed inside a job instead of at the root level)

**Prediction Question Answer:**
*"SAST on a 50,000-line codebase runs in 4 minutes. You add 5,000 lines (10% more code). Will SAST take longer?"*

Answer: Likely not proportionally longer. SAST analyzers process files independently, and modern analyzers (like Semgrep) run in parallel across files. A 10% code increase may add a few seconds, not 24 more seconds. The key insight: SAST scaling is roughly sublinear for typical codebases. However, if the new microservice uses a different language that requires a new analyzer to be started, there's a fixed startup cost (~30 seconds) for that analyzer regardless of code size.

---

### Lab 1.2 — Dependency Scanning

**Key concept to explain first:**
*"Dependency Scanning doesn't look at your code at all. It reads the lock file — `package-lock.json` for Node.js. It extracts every package name and version, including all the transitive dependencies your packages depend on, and checks each one against a vulnerability database. That database is updated daily by GitLab from the National Vulnerability Database, OSV, and GitHub Security Advisories."*

**The sample project's intentional vulnerability:**
The project uses `lodash` version `4.17.4`. This version is vulnerable to **CVE-2019-10744** (prototype pollution). The fixed version is `4.17.21`. Students should see this in their Dependency Scanning results after the pipeline runs.

**What to look for in the Vulnerability Report:**
1. Filter by **Type: Dependency Scanning**
2. Click a finding → Look for:
   - The CVE number (e.g., `CVE-2019-10744`)
   - The affected package name and version (`lodash 4.17.4`)
   - The fixed version (`4.17.21`)
   - Severity level

**If Dependency Scanning shows no findings:**
- Verify `package-lock.json` is committed to the repo (it must be present — the scanner reads the lock file, not `package.json`)
- Check the pipeline log for the `gemnasium-dependency_scanning` job
- Verify `lodash: 4.17.4` appears in `package-lock.json`

---

### Lab 1.3 — Container Scanning

**Important context to give students before the lab:**
*"Container Scanning is different from Dependency Scanning. Dependency Scanning looks at your npm packages. Container Scanning looks inside the Docker image itself — the operating system packages, the Node.js runtime, everything in the container layers. Our base image is `node:16-slim`, and Node 16 is end-of-life. That means the OS-level packages haven't received security patches. Container Scanning will find those OS CVEs."*

**What `$CI_REGISTRY_IMAGE` and `$CI_COMMIT_SHA` are:**
- `$CI_REGISTRY_IMAGE` — automatically set by GitLab to your project's container registry URL (e.g., `registry.gitlab.com/your-username/your-project`)
- `$CI_COMMIT_SHA` — the full SHA hash of the current commit (e.g., `a1b2c3d4...`)
- Together: `$CI_REGISTRY_IMAGE:$CI_COMMIT_SHA` — a unique tag for this specific build

**What students should observe after Container Scanning runs:**
- 5–20 CVE findings from OS packages (the exact number varies based on when GitLab's database was last synced)
- Most will be **Medium** severity from `node:16-slim`'s base Debian packages
- The **fix** for most of these: upgrade from `node:16-slim` to `node:20-slim` in the Dockerfile

**The `needs: [build-image]` explanation (students always ask this):**
*"The build-image job builds and pushes the Docker image. Container Scanning pulls that image to scan it. If Container Scanning runs before build-image finishes, the image doesn't exist yet and the scan fails with 'image not found'. The `needs:` keyword tells GitLab: don't start this job until `build-image` completes. It's a dependency declaration."*

---

### Lab 1.4 — DAST

**The training shortcut:** Use `http://testphp.vulnweb.com` as the target URL. This is a deliberately vulnerable PHP application maintained by the OWASP ZAP team for exactly this purpose. Students are allowed to scan it.

**What DAST actually does (simplified explanation):**
*"DAST sends real HTTP requests to a running application. It tries SQL injection payloads in every form field, XSS vectors in every URL parameter, path traversal attempts. It watches how the application responds. SAST looks at code patterns — DAST actually attacks the live application. They find different things. SAST is faster and runs early in the pipeline; DAST is slower and runs after deployment."*

**Time warning:** Tell students before they start: *"DAST takes 5–10 minutes minimum for a passive scan. Start it running, then we'll keep going and check back."*

**If DAST finds zero vulnerabilities:**
- The target site may be temporarily down — `http://testphp.vulnweb.com` is external and occasionally unavailable
- In that case: show your pre-run demo results and explain what they would see
- Don't let this block the rest of the session

---

### Lab 1.5 — Secret Detection

**The cleanup step students miss:**
After testing with the fake AWS key, students need to remove it from git history, not just delete the file. If they just do `git rm .env.test && git commit`, the secret is still in the previous commit and visible in `git log`.

**Correct cleanup steps:**
```bash
# Remove the file and its history with a revert commit (simplest for training):
git rm .env.test
git commit -m "cleanup: remove secret detection test file"
git push
# This creates a new commit that removes the file.
# The old commit still exists in history but the file is gone from the working tree.
# For a real secret: use git-filter-repo to scrub it from all history, then force-push.
```

**Say:** *"In production, if you accidentally committed a real secret, deleting the file isn't enough — the secret is still in git history. Anyone with repo access can `git log -p` and see it. You must rotate the secret immediately (treat it as compromised) AND use a tool like `git-filter-repo` to scrub the history, then force-push. For this lab, just doing the cleanup commit is enough."*

---

### Lab 1.6 — API Fuzz Testing

**Navigation note:** API Fuzz Testing is in a separate template from SAST and Dependency Scanning. It requires a running application, so it only makes sense post-deployment.

*"For this lab, we're pointing the fuzzer at `testphp.vulnweb.com` — the same test site we used for DAST. In your production pipeline, you'd point it at your staging environment URL."*

**If students ask about `api/openapi.yml`:** The file exists in `sample-project/api/openapi.yml`. It defines the endpoints: `/health`, `/auth/login`, and `/payments`. The fuzzer reads this spec and generates requests for each endpoint.

---

### Lab 1.7 — Vulnerability Triage

**This is one of the highest-value labs — give it the full time.**

**Walk through it live on your demo project while students follow on theirs:**

1. Open **Secure → Vulnerability Report** → click the SQL injection finding in `app/auth/login.js`
2. Show the finding details: CVE or CWE ID, description, affected file, line number
3. Click **Confirm** → explain: *"This means 'I've reviewed this finding and agree it's a real vulnerability, not a false positive.'"*
4. Click **Create Issue** → show the pre-populated issue: *"Notice GitLab filled in the title, description, and linked the issue to this vulnerability. This is the integration — security finding creates a work item automatically. No copy-paste."*
5. Set **Due Date** to today → assign to yourself
6. Go back to Vulnerability Report → the finding now shows a linked issue icon
7. Show students how to fix the code: in `app/auth/login.js`, change `loginUser()` to use the parameterized `loginUserSecure()` function
8. After pushing the fix, show how the vulnerability status changes to **Resolved** in the next pipeline run

---

### Lab 1.8 — Compliance Frameworks

**This is advanced — if you're running low on time, make this optional.**

**What a Compliance Framework actually does (simplified):**
*"Imagine you have 20 projects in your group. You want every single one to run SAST before merging. Without Compliance Frameworks, you'd have to add SAST to all 20 `.gitlab-ci.yml` files. And if a developer removes it from their project, you wouldn't notice. Compliance Frameworks inject a pipeline you define into every project's pipeline — and the project maintainer can't remove it."*

**The two-project setup that confuses everyone:**
A Compliance Framework requires:
1. A dedicated "compliance project" that holds the compliance YAML file (this is NOT the project being secured)
2. The framework applied to the GROUP (which then affects all projects in the group)

**Step-by-step (what students should do, not just what the README shows):**
```
1. Create a NEW project in your group named "compliance-configs"
2. In that project, create compliance/compliance-pipeline.yml
   (use the code from Lab 1.8 in the README)
3. Commit and push it
4. Navigate to: Group → Settings → Compliance → Compliance frameworks → New framework
5. Name: "Security Baseline"
6. Pipeline configuration: compliance-configs/compliance/compliance-pipeline.yml@main
   (format: project-path/file-path@branch)
7. Apply the framework to your main project:
   Your project → Settings → General → Compliance framework → Select "Security Baseline"
8. Now push a commit to your main project — the pre-compliance stage should run first
```

**Verification:** The pipeline for your main project should now show a `pre-compliance` stage before your existing stages.

---

## Answer Keys — Exit Check Questions

### Question 1 (Level 2)
*"What file format do all GitLab security scanners emit? Why does this matter for third-party scanners?"*

**Answer:** All GitLab security scanners emit **JSON files in GitLab's Security Report Schema** format. Each scanner type has its own schema (e.g., `gl-sast-report.json`, `gl-dependency-scanning-report.json`). The schema defines required fields: finding ID, severity, CVE/CWE identifier, affected file/package, description, and remediation advice.

Why it matters for third-party scanners: if a tool like Snyk, Veracode, or Semgrep (non-GitLab ruleset) can output a JSON file that matches GitLab's schema, GitLab will import those findings directly into the Vulnerability Report and Security Dashboard. Teams don't have to switch scanners — they just need to translate the output format. GitLab provides official converters for several common formats.

---

### Question 2 (Level 3)
*"You add a new npm package today. Dependency Scanning passes with zero findings. Is your application free of vulnerability from that package?"*

**Answer:** No — "zero findings" means "no known vulnerabilities at this moment in GitLab's advisory database." This can be wrong under two conditions:

1. **Advisory lag:** A CVE has been published to NVD but hasn't been ingested into GitLab's advisory database yet. Typical lag: < 24 hours for critical CVEs, sometimes longer for lower-severity ones.

2. **Zero-day:** The package has an undisclosed vulnerability that no one has found yet. No advisory exists, so no scanner anywhere can detect it. Only becomes visible after public disclosure.

The practical takeaway: Dependency Scanning gives you defense against known vulnerabilities. It's not a guarantee that packages are safe — only that they don't have publicly known issues at the time of the scan.

---

### Question 3 (Level 4)
*"DAST fails with a timeout error. Walk through the three most likely root causes and how you'd distinguish them."*

**Answer:**

1. **Target URL is unreachable from the runner** — DAST never established a connection. Distinguish by: checking the job log for "connecting to..." messages. If you see "Connection refused" or "No route to host", the URL is wrong or the target is on a private network the runner can't reach. Fix: use a public staging URL, or set up GitLab Review Apps.

2. **Target is reachable but responding too slowly** — DAST connected but the application is slow or crash-looping under the scan load. Distinguish by: you'll see some scan results in the log (e.g., "spider found 3 URLs") before the timeout. Fix: increase `DAST_TIMEOUT` variable, or ensure staging has sufficient resources.

3. **DAST configuration error (wrong variable or auth)** — DAST starts but can't authenticate or navigate the app. Distinguish by: the log shows "Active Scan" starting but 0 vulnerabilities found, or authentication errors. Fix: check `DAST_WEBSITE` is correct and `DAST_AUTH_URL` / `DAST_USERNAME` are set if the app requires login.

To distinguish in order: check the log for the earliest error message. "Connection" errors → cause 1. Partial scan output before timeout → cause 2. Authentication errors or all 200 responses but 0 findings → cause 3.

---

## Timing Guide

| Section | Time |
|---|---|
| Pain + Mechanism walkthrough | 15 min |
| Lab 1.1 (SAST) | 15 min |
| Lab 1.2 (Dependency Scanning) | 10 min |
| Lab 1.3 (Container Scanning) | 10 min |
| Lab 1.4 (DAST) | 5 min (start it, let it run) |
| Lab 1.5 (Secret Detection) | 5 min |
| Lab 1.6 (API Fuzzing) | 5 min (demo only, skip if behind) |
| Lab 1.7 (Vulnerability Triage) | 15 min |
| Lab 1.8 (Compliance) | 5 min (demo only) |
| Exit Check + discussion | 5 min |
| **Total** | **90 min** |

---

## Lab Dependencies

Labs must be done in order — each builds on the previous:

```
Lab 1.1 (SAST must run) 
  → enables Lab 1.7 (need findings to triage)
Lab 1.3 (build-image job must push an image) 
  → enables Container Scanning
Labs 1.1 + 1.2 + 1.3 must complete 
  → enables Lab 1.7 (full vulnerability report)
```

If a student can't complete a lab, they can observe yours on the projector and continue to the next one.
