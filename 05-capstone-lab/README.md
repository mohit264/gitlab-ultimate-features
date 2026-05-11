# Module 05 — Hands-on Capstone Lab & Q&A

> **Duration:** 45 minutes  
> **Format:** Independent, scenario-driven. No trainer assistance until Q&A.

---

## The Scenario

You are the lead DevOps engineer at **FinSecure** — a B2B fintech company that processes payment transactions. Your team has just received a GitLab Ultimate license. The CISO has mandated:

1. **All production deployments must be approved by a human**
2. **Every MR must pass security scans before merge**
3. **No secrets committed to the repository — ever**
4. **Leadership needs weekly visibility into delivery metrics**

You have 40 minutes to implement this end-to-end using your training project.

---

## Capstone Task List

Complete all tasks in order. Each task builds on the previous.

---

### Task 1 — Secure the Pipeline (15 minutes)

**Objective:** A `.gitlab-ci.yml` that runs SAST, Dependency Scanning, and Secret Detection on every MR.

```yaml
# Starter template — complete the missing parts:

stages:
  - test
  - security
  - build
  - deploy

# YOUR TASK: Include the three security scanner templates

include:
  # Add SAST template here
  # Add Dependency Scanning template here
  # Add Secret Detection template here

variables:
  SAST_EXCLUDED_PATHS: "spec, test, tests"
  
unit-test:
  stage: test
  image: node:18-alpine
  script:
    - npm ci
    - npm test
  artifacts:
    reports:
      junit: junit.xml

build:
  stage: build
  image: docker:24
  services:
    - docker:24-dind
  script:
    - docker login -u $CI_REGISTRY_USER -p $CI_REGISTRY_PASSWORD $CI_REGISTRY
    - docker build -t $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA .
    - docker push $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA

deploy-production:
  stage: deploy
  script:
    - echo "Deploying $CI_COMMIT_SHA to production"
  environment:
    # YOUR TASK: Set environment name for DORA tracking
    name: ???
    url: https://finsecure.example.com
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
      when: ???    # YOUR TASK: should this be automatic or manual? Why?
```

**Deliverable:** Push this `.gitlab-ci.yml` and verify:
- [ ] Pipeline runs with 3 security scan jobs visible
- [ ] Vulnerability Report shows findings (check for lodash CVE in sample project)
- [ ] Environment named `production` appears in Deployments

---

### Task 2 — Triage a Vulnerability (5 minutes)

1. Navigate to **Secure → Vulnerability Report**
2. Find the **highest-severity** vulnerability in your project
3. Perform full triage:
   - Set status to **Confirmed**
   - Click **Create Issue** — verify the issue is pre-populated with CVE details
   - Assign the issue to yourself
   - Set **Due Date** to tomorrow
   - In the issue description, add the remediation plan (the fixed package version)

**Deliverable:** A confirmed vulnerability with a linked, assigned issue.

---

### Task 3 — Build the Epic Roadmap (10 minutes)

**Scenario:** FinSecure has two Q3 initiatives. Build the hierarchy:

```
Epic: FinSecure Q3 Security Hardening
├── Child Epic: Authentication Overhaul
│   ├── Issue: Implement MFA for all admin users
│   ├── Issue: Enforce password complexity policy (min 12 chars)
│   └── Issue: Audit and rotate all service account tokens
└── Child Epic: Dependency Hygiene
    ├── Issue: Remediate all Critical CVEs (from vulnerability triage above)
    └── Issue: Set up automated dependency update MRs (Renovate or Dependabot)
```

After building:
1. Set **health status** on "Authentication Overhaul": **On track**
2. Set **health status** on "Dependency Hygiene": **Needs attention** (because you just found CVEs)
3. Navigate to **Group → Plan → Roadmap** and verify both Epics appear on the timeline

**Deliverable:** Roadmap showing two child Epics with health status indicators.

---

### Task 4 — Deploy with Approval Controls (5 minutes)

1. **Protect the production environment:**
   - Project → Settings → CI/CD → Protected Environments
   - Protect `production`
   - Required approvals: 1
   - Approvers: Maintainers
   - ☑ Approver cannot be the deployer

2. **Create CODEOWNERS file:**
```bash
# /CODEOWNERS

# Security-sensitive files require security team approval
/app/auth/**          @your-username
/.gitlab-ci.yml       @your-username

# Everything else
*                     @your-username
```

3. **Trigger the deployment:**
   - Push a commit to `main`
   - Watch the pipeline pause at `deploy-production`
   - Find the pending deployment in **Deployments → Environments → production**
   - Approve it (you'll be approving your own here — in production, a different person would)

**Deliverable:** Screenshot (or trainer observation) of a successfully approved deployment.

---

### Task 5 — Verify DORA Metrics (5 minutes)

After your approved deployment:
1. Project → **Analyze** → **CI/CD Analytics** → **DORA Metrics**
2. You should see **Deployment Frequency** updated
3. Check **Lead Time for Changes** — note the timestamp delta

**Reflection question:**
> Your Deployment Frequency shows 1 deployment today. What would you need to change in your workflow to move from 1/week to 5/day, without compromising the security controls you just configured?

Write your answer in a GitLab Issue titled: "DORA Improvement Plan Q3" and add it to the "FinSecure Q3 Security Hardening" Epic.

---

## Bonus Tasks (if time permits)

### Bonus A — Secret Detection Test
```bash
# Create a test file and verify Secret Detection catches it
echo "GITLAB_TOKEN=glpat-xxxxxxxxxxxxxxxxxxxx" > .secrets-test
git add .secrets-test
git commit -m "test: secret detection"
git push

# Expected: pipeline fails at secret-detection job
# Verify: Vulnerability Report shows "Secret detected" finding
# Clean up: git rm .secrets-test && git commit -m "cleanup" && git push
```

### Bonus B — Value Stream Analytics
1. Group → **Analyze** → **Value Stream Analytics**
2. Create a new Value Stream with stages:
   - Issue created → Issue assigned
   - Issue assigned → First commit
   - First commit → MR merged
   - MR merged → Deployment
3. Observe which stage has the longest median time in your training data

### Bonus C — Compliance Framework
Create a compliance framework that requires SAST to be included in every project's pipeline:

```yaml
# compliance/enforce-sast.yml
pre-compliance-check:
  stage: .pre
  image: alpine:latest
  script:
    - |
      echo "Verifying SAST is included..."
      if grep -q "Security/SAST" $CI_CONFIG_PATH 2>/dev/null; then
        echo "✓ SAST template included"
      else
        echo "✗ SAST template missing — this pipeline violates security policy"
        exit 1
      fi
```

---

## Capstone Review Checklist

Before Q&A begins, verify:

```
Security:
[ ] SAST, Dependency Scanning, Secret Detection running in pipeline
[ ] At least one vulnerability found, confirmed, and linked to an issue
[ ] Pipeline requires passing security checks before deploy

Planning:
[ ] Multi-level Epic hierarchy created with health status
[ ] Both Epics appear on Group Roadmap
[ ] DORA Improvement Plan issue created and linked to Epic

CI/CD Controls:
[ ] Production environment protected with approval requirement
[ ] CODEOWNERS file committed and enforced
[ ] At least one deployment successfully approved

Analytics:
[ ] DORA Deployment Frequency shows at least 1 deployment
[ ] Value Stream Analytics showing at least one stage with data
```

---

## Q&A Guidance — Questions to Bring

The best Q&A questions come from **hitting a wall** during the lab. Here are prompts if you're stuck:

- "My DAST found 0 vulnerabilities even though the app is clearly vulnerable. Why?"
- "How do I handle a vulnerability that is a known false positive — I don't want to see it every time?"
- "Can I use GitLab Duo to write my `.gitlab-ci.yml`?"
- "We use Terraform for infrastructure. How does GitLab IaC Scanning work?"
- "How do I migrate from Jenkins to GitLab CI/CD?"
- "What's the maximum depth for nested Epics?"
- "Can DORA metrics be pulled into an external dashboard like Grafana?"

---

## Post-Training: Next Steps

### GitLab Certification Paths

| Certification | Covers | Difficulty |
|---|---|---|
| GitLab Certified Associate | Platform basics, CI/CD fundamentals | Beginner |
| GitLab Certified CI/CD Specialist | Advanced pipelines, runners | Intermediate |
| GitLab Certified Security Specialist | DevSecOps, scanners, compliance | Intermediate |
| GitLab Certified Project Management Associate | Epics, planning, roadmaps | Beginner |

**Start with:** `https://gitlab.com/learn`

### Self-Study Resources

```
Official Docs:         https://docs.gitlab.com
GitLab Learn:          https://about.gitlab.com/learn
CI/CD YAML reference:  https://docs.gitlab.com/ee/ci/yaml/
Security scanning:     https://docs.gitlab.com/ee/user/application_security/
DORA metrics:          https://docs.gitlab.com/ee/user/analytics/dora_metrics.html
```

### Labs to Run in Your Own Environment After Today

1. **Integrate PagerDuty** with GitLab incidents → enables Time to Restore DORA metric
2. **Set up Review Apps** → enables DAST on every MR against a live preview URL
3. **Configure Renovate or Dependabot** → automated dependency update MRs
4. **Integrate Slack notifications** → pipeline status, vulnerability alerts in Slack
5. **Explore GitLab Kubernetes Agent (agentk)** → GitOps-style deployments to Kubernetes

---

## Trainer Notes (For Reference)

**Common capstone blockers:**
- Runners out of minutes → remind students to use self-hosted runner or check minute quota
- DORA not showing → environment must be named exactly `production` (case-sensitive)
- Approval not triggering → check that the deployer is different from the approver OR that "approver cannot be deployer" is unchecked for solo testing

**Discussion questions for Q&A:**
1. "If your company already has Snyk for security scanning, how would you integrate it with GitLab instead of replacing it?"
2. "GitLab can scan for vulnerabilities — but it can't fix your developers' knowledge gaps. What's the organizational change that makes DevSecOps actually work?"
3. "You now have DORA metrics for your team. In 90 days, what would 'success' look like, and how would you know you'd achieved it?"
