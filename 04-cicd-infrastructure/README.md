# Module 04 — CI/CD & Infrastructure

> **Duration:** 75 minutes  
> **Pillars covered:** 50k CI/CD Minute Budget · Protected Environments · MR Approval Rules · Runner Management

---

## The Pain (Start Here)

A team has a CI/CD pipeline. It runs on every push. Over 6 months:

- A developer pushes a broken `main` by accident — the bug reaches production in 20 minutes
- A junior engineer approves their own MR (the only reviewer)
- A pipeline deploys to production at 11 PM on a Friday — nobody is around
- The team's CI/CD bill triples because nobody noticed a test job looping forever

### Root Cause

CI/CD pipelines without **governance controls** are as dangerous as having no pipeline at all. Fast delivery without guardrails is just fast failure delivery.

GitLab Ultimate's CI/CD layer provides:
- **Runner budget controls** — prevent runaway compute costs
- **Protected Environments** — deploy gates with human approval
- **MR Approval Rules** — enforce code review standards before merge

---

## Section 4.1 — Runner Architecture & the 50k Minute Budget

### How GitLab Runners Work (Internals)

```
Developer pushes code
        │
        ▼
  GitLab Coordinator (gitlab.com)
  - Creates pipeline record
  - Assigns jobs to available runners
        │
        ├── GitLab-Hosted Runners (SaaS)
        │   Managed by GitLab, billed by minute
        │   Located: Google Cloud us-east1
        │
        └── Self-Hosted Runners
            Your infrastructure, your cost
            You register them; they poll the coordinator
```

**The polling mechanism:**
```
Runner process (on your server/K8s/VM)
        │
        └── Every 3 seconds: GET /api/v4/jobs/request
                │
                If job available → download job payload
                Execute job script in isolated environment
                Stream logs back to coordinator
                Upload artifacts
                Report status (success/failure)
```

### The 50,000 Minute Budget (Ultimate)

GitLab Ultimate includes **50,000 CI/CD minutes per month** for GitLab-hosted runners. Each minute counts as:
- **Linux small runner:** 1x multiplier = 1 minute per real minute
- **Linux medium runner:** 2x multiplier = 2 minutes per real minute
- **macOS runner:** 25x multiplier (very expensive — avoid for non-iOS)
- **Windows runner:** 2x multiplier

### Lab 4.1a — Check and Manage Minute Usage

```bash
# View current usage
# Group → Settings → Usage Quotas → CI/CD minutes

# You'll see:
# - Minutes used this month: N / 50,000
# - Projects consuming the most minutes
# - Daily breakdown chart
```

### Lab 4.1b — Optimize Pipeline to Reduce Minute Consumption

**Problem:** Every job runs from scratch. A 500MB Docker image is pulled every job.

**Solution 1: Cache dependencies**
```yaml
# .gitlab-ci.yml

variables:
  npm_config_cache: "$CI_PROJECT_DIR/.npm"

cache:
  key:
    files:
      - package-lock.json     # Cache invalidates only when lockfile changes
  paths:
    - .npm/
    - node_modules/

install:
  stage: install
  script:
    - npm ci --cache .npm --prefer-offline
```

**Solution 2: Parallel jobs with rules to skip unnecessary work**
```yaml
# Only run tests if source files changed; skip if only docs changed
test:
  stage: test
  script:
    - npm test
  rules:
    - if: '$CI_PIPELINE_SOURCE == "merge_request_event"'
      changes:
        - src/**/*
        - test/**/*
    - if: '$CI_COMMIT_BRANCH == "main"'
```

**Solution 3: Use interruptible pipelines**
```yaml
# If a new commit is pushed to the same MR, cancel the old pipeline
workflow:
  rules:
    - if: '$CI_PIPELINE_SOURCE == "push"'
      when: never        # Don't run duplicate push pipelines for MRs
    - when: always

test:
  interruptible: true    # This job can be cancelled mid-run if superseded
```

### Lab 4.1c — Register a Self-Hosted Runner (Optional Extension)

```bash
# On any Linux machine with Docker:

# Step 1: Install GitLab Runner
curl -L "https://packages.gitlab.com/install/repositories/runner/gitlab-runner/script.deb.sh" | sudo bash
sudo apt-get install gitlab-runner

# Step 2: Register (get token from: Project → Settings → CI/CD → Runners → New runner)
sudo gitlab-runner register \
  --url "https://gitlab.com" \
  --token "glrt-XXXXXXXXXXXX" \
  --executor "docker" \
  --docker-image "alpine:latest" \
  --description "Training runner - Docker executor" \
  --tag-list "docker,self-hosted" \
  --run-untagged false

# Step 3: Verify
sudo gitlab-runner status
sudo gitlab-runner list
```

**Runner Executors — Choose Based on Workload:**

| Executor | Use when | Avoid when |
|---|---|---|
| Docker | Containerized workloads, security matters | No Docker available, Windows jobs |
| Shell | Persistent state needed, very fast iteration | Multi-tenant runners (security risk) |
| Kubernetes | Cloud-native, auto-scaling | Small teams, no K8s expertise |
| Docker Machine | Auto-scaling on AWS/GCP | Being deprecated (use K8s executor) |

---

## Section 4.2 — Protected Environments

### The Pain

CI/CD pipelines are powerful. Too powerful without gates:

- Any developer with `Developer` role can trigger a deploy to production
- A pipeline can deploy at any time, even during a maintenance window blackout
- No human approval is required before a multi-million-dollar production system is modified

### Mechanism: Protected Environments

A Protected Environment adds a **deployment approval gate** in front of an environment. The pipeline pauses at the deploy job and waits for a human to approve before proceeding.

```
Pipeline reaches deploy-production job
        │
        ▼
  Environment: "production" is PROTECTED
        │
        ▼
  GitLab creates Deployment record: status = "blocked"
        │
        ▼
  Approval required from: [list of authorized roles/users]
        │
        ├── Authorized user approves → job resumes → deployment proceeds
        │
        └── Nobody approves within timeout → deployment expires → must re-trigger
```

### Lab 4.2 — Configure a Protected Environment

**Step 1: Create the protection rule**
```bash
# Project → Settings → CI/CD → Protected Environments → Protect an environment

Environment name: production
Allowed to deploy: Maintainers
Approval rules:
  - Required approvals: 1
  - Approvers: [Maintainers group OR specific user]
  - Approver cannot be the deployer: ✓ (enforce 4-eyes principle)
```

**Step 2: Trigger a deployment and observe the gate**
```yaml
# .gitlab-ci.yml

deploy-production:
  stage: deploy
  script:
    - echo "Deploying to production..."
    - ./scripts/deploy.sh
  environment:
    name: production
    url: https://myapp.example.com
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
      when: manual          # Manual trigger (extra safety)
```

After the pipeline runs to the deploy job:
1. Pipeline shows the `deploy-production` job as **Blocked**
2. Authorized approver visits: **Deployments → Environments → production → pending approvals**
3. Approver reviews deployment details and clicks **Approve**
4. Job resumes and deployment proceeds

**Deployment approval audit trail:**
Every approval is recorded with: approver name, timestamp, commit SHA, and pipeline ID. This creates the audit evidence needed for SOC2, ISO 27001, and change management compliance.

### Lab 4.2b — Deployment Freeze Windows

Prevent all deployments during business-critical periods (fiscal close, peak traffic events):

```bash
# Project → Settings → CI/CD → Deployment freeze

Freeze period: 
  Start: 0 0 * * 5     # Friday midnight (cron syntax)
  End:   0 8 * * 1     # Monday 8 AM
  Timezone: Asia/Kolkata
```

During a freeze period, any `deploy` job to a protected environment will **fail automatically** with: `Deployment is frozen and cannot proceed during freeze window`.

---

## Section 4.3 — MR Approval Rules

### The Pain

"Code review" is a process. But without enforcement, it degrades:
- Developers approve their own MRs under time pressure
- Junior engineers approve senior engineers' code without actually reviewing it
- Security-sensitive code changes pass review by people without security expertise
- A critical bug reaches production because "it looked fine"

### Mechanism: Approval Rules

GitLab MR Approval Rules define **who must approve**, **how many approvals are needed**, and **under what conditions**.

```
MR opened
    │
    ▼
Approval Rules evaluate:
  - Minimum approvals required: N
  - Required approvers: specific users or groups
  - Code owner approval: must be approved by the owner of changed files
  - Security approval: if security scan found new critical vulns, SAST approval required
    │
    ▼
All rules satisfied? → Merge button becomes active
Not satisfied? → Merge button disabled (cannot bypass)
```

### Lab 4.3a — Project-Level Approval Rules

```bash
# Project → Settings → Merge Requests → Approval Rules

Rule 1: "General Review"
  Required approvals: 2
  Eligible approvers: All Members with Developer role or above

Rule 2: "Security Review"  
  Required approvals: 1
  Eligible approvers: [Security Team group]
  Activation: When security scan finds new High or Critical vulnerability
```

**Enforce the rules (prevent bypass):**
```bash
# Project → Settings → Merge Requests

☑ Prevent approval by author
☑ Prevent approvals by users who add commits
☑ Remove all approvals when new commits are pushed
☑ Require password to approve
```

### Lab 4.3b — Code Owners

Code Owners defines **who owns which files** and requires their approval when those files are changed.

**Step 1: Create CODEOWNERS file**
```bash
# Create /CODEOWNERS in your repo root

# Global owners (own everything not overridden)
* @engineering-team

# Security-sensitive files require security team approval
/app/auth/**          @security-team @lead-engineer
/app/payments/**      @security-team @payments-team
/.gitlab-ci.yml       @devops-team
/CODEOWNERS           @lead-engineer   # Meta: changes to this file need lead approval

# Infrastructure as code
/terraform/**         @platform-team
/kubernetes/**        @platform-team

# Documentation doesn't require security review
/docs/**              @any-contributor
```

```bash
git add CODEOWNERS
git commit -m "chore: add code ownership rules"
git push
```

**Step 2: Enable Code Owner approval in MR settings**
```bash
# Project → Settings → Merge Requests

☑ Require approval from code owners
```

**Test it:**
1. Create a new branch, modify `/app/auth/login.js`
2. Open an MR
3. Observe: Approval rule now shows "Required: @security-team approval"
4. Merge is blocked until someone from `@security-team` approves

### Lab 4.3c — Approval Rules at Group Level (Push Down to All Projects)

For enterprise compliance, define approval rules **once at the group level** and apply to all projects:

```bash
# Group → Settings → General → Merge Request Approvals
# Create group-level approval rules that cascade to all projects

# OR use Compliance Frameworks (from Module 1) to enforce pipeline-level checks
# that mirror approval requirements
```

---

## Section 4.4 — Complete CI/CD Pipeline (Putting It All Together)

Here is a production-grade `.gitlab-ci.yml` incorporating everything from today:

```yaml
# .gitlab-ci.yml — GitLab Ultimate Production Template

stages:
  - install
  - test
  - security
  - build
  - deploy-staging
  - dast
  - deploy-production

variables:
  npm_config_cache: "$CI_PROJECT_DIR/.npm"
  IMAGE_TAG: $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA
  DAST_WEBSITE: "https://staging.myapp.com"

cache:
  key:
    files:
      - package-lock.json
  paths:
    - .npm/
    - node_modules/

# ─── Install ─────────────────────────────────
install-deps:
  stage: install
  image: node:18-alpine
  script:
    - npm ci --cache .npm --prefer-offline
  interruptible: true

# ─── Unit Tests ──────────────────────────────
unit-tests:
  stage: test
  image: node:18-alpine
  script:
    - npm test
  artifacts:
    reports:
      junit: junit.xml
      coverage_report:
        coverage_format: cobertura
        path: coverage/cobertura-coverage.xml
  interruptible: true

# ─── Security ────────────────────────────────
include:
  - template: Security/SAST.gitlab-ci.yml
  - template: Security/Dependency-Scanning.gitlab-ci.yml
  - template: Security/Secret-Detection.gitlab-ci.yml
  - template: Security/Container-Scanning.gitlab-ci.yml
  - template: Security/DAST.gitlab-ci.yml

container_scanning:
  needs: [build-image]
  variables:
    CS_IMAGE: $IMAGE_TAG

# ─── Build ───────────────────────────────────
build-image:
  stage: build
  image: docker:24
  services:
    - docker:24-dind
  script:
    - docker login -u $CI_REGISTRY_USER -p $CI_REGISTRY_PASSWORD $CI_REGISTRY
    - docker build -t $IMAGE_TAG .
    - docker push $IMAGE_TAG
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"

# ─── Deploy Staging ───────────────────────────
deploy-staging:
  stage: deploy-staging
  script:
    - ./scripts/deploy.sh staging
  environment:
    name: staging
    url: https://staging.myapp.com
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
  needs: [build-image, unit-tests]

# ─── Deploy Production ───────────────────────
deploy-production:
  stage: deploy-production
  script:
    - ./scripts/deploy.sh production
  environment:
    name: production
    url: https://myapp.com
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
      when: manual
  needs: [deploy-staging]
```

---

## Trade-offs Summary

| Feature | Protection | Cost |
|---|---|---|
| Protected Environments | Prevents unauthorized deploys | Adds human latency to deployments |
| Required Approvals (2+) | Reduces merge mistakes | Slows down low-risk changes |
| Code Owners | Domain expert review | Can create bottlenecks around key reviewers |
| Self-hosted Runners | No minute billing | You own maintenance, security, and scaling |
| Freeze Windows | Prevents high-risk deploys | Can block urgent hotfixes |

---

## Failure Modes

| Failure | Root cause | Fix |
|---|---|---|
| Deploy job never gets approved | Approver not notified | Check notification settings; use `@mention` in deployment notes |
| "Cannot merge" despite having approvals | "Remove approvals when commits added" is enabled; a new commit was pushed | Re-approve after the last commit |
| Runner registered but jobs don't pick it up | Runner tagged with `self-hosted` but job has no matching tag | Either remove `run-untagged: false` or add tag to job |
| Pipeline minute usage spikes suddenly | A job has no timeout and is hanging | Set `timeout: 30 minutes` on all jobs; monitor usage weekly |
| Code Owner approval not required | CODEOWNERS file in wrong location or wrong branch | CODEOWNERS must be in repo root, on the default branch |

---

## Exit Check — Answer Without Notes

1. **(L2)** How does a GitLab Runner know a job is available for it to execute? Describe the polling mechanism.
2. **(L3)** You have a protected environment with required approval. A critical production outage occurs at 2 AM. The single authorized approver is asleep and unreachable. Walk through the options available to you — and what each one costs.
3. **(L4)** Your pipeline passes all checks and the deploy job is approved. The deployment succeeds. 10 minutes later you receive an incident alert. Walk through the rollback workflow in GitLab — what buttons do you press, and what does GitLab do internally when you roll back?
