# Solution — Module 04: CI/CD & Infrastructure

## What This Solution Contains

| File | Purpose |
|---|---|
| `.gitlab-ci.yml` | Full production pipeline with approval gates, freeze windows, and cost optimizations |
| `CODEOWNERS` | Complete ownership rules for security-sensitive paths |
| `scripts/deploy.sh` | Deployment script with rollback capability |

---

## Runner Architecture: Why the 50k Minute Budget Matters

GitLab-hosted runners are priced by **compute minute multiplier**, not wall-clock time:

```
1 hour on Linux small (1x)  = 60 minutes consumed
1 hour on Linux medium (2x) = 120 minutes consumed
1 hour on macOS (25x)       = 1,500 minutes consumed
```

At 50,000 minutes/month, a single macOS job running 33 hours/month exhausts the entire budget. Teams with iOS apps often use 80%+ of their budget on macOS runners for a single app.

**Budget preservation strategies in this pipeline:**

1. **Cache with lock-file keying** — `npm ci` with a warm cache runs in ~10s instead of ~60s
2. **`interruptible: true`** — if a new commit is pushed to the same MR branch, the old pipeline is cancelled before it consumes more minutes
3. **`changes:` rules** — SAST and dependency scanning only run when source files change; skipped for docs-only commits
4. **`rules: if: never` on merge request pipelines for deploy jobs** — deploy jobs never trigger from MR pipelines, only from branch pipelines

---

## Protected Environments: The Four-Eyes Principle

The most important security control in Module 04 is the deployment approval gate. Here's what it enforces:

```
Developer A: pushes code → pipeline runs → deploy job is "Blocked"
Developer B (Maintainer): reviews the deployment → clicks Approve
Deploy job resumes → deployment proceeds
```

**Why "Approver cannot be the deployer"?**

Without this constraint, a developer can approve their own production deployment. This defeats the purpose of the approval gate — it becomes a checkbox that one person clicks before proceeding with their own change.

**What the audit trail contains:**

Every approved deployment records:
- Who triggered the deployment (the deployer)
- Who approved it (the approver — must be a different person)
- When the approval happened
- The pipeline ID, commit SHA, and environment name

This is the artifact that satisfies SOC2 CC8.1 (change management evidence) and ISO 27001 A.12.1.2 (change management procedures).

**The 2 AM emergency scenario:**

If a critical production outage requires an immediate deployment and the approver is unreachable:
1. Short term: Temporarily change the Protected Environment to allow the deployer to also approve (self-approval), deploy, then revert the setting. Document this exception in an issue.
2. Better: Have at least 2 authorized approvers. Configure the approval rule with "Required approvals: 1, Any Maintainer" rather than a specific named user.
3. Best: Ensure your on-call rotation includes at least one authorized approver at all times.

---

## CODEOWNERS: Why Path Order Matters

GitLab reads CODEOWNERS from **bottom to top** — the last matching rule wins. This is opposite to how most people read files.

```
# This file:
*                      @engineering
/app/auth/**           @security-team @engineering

# Result for /app/auth/login.js: @security-team @engineering (bottom rule wins)
# Result for /app/payments/payment.js: @engineering (top rule wins)
```

Common mistake: putting specific rules before catch-all rules, then wondering why the specific rules don't apply. Move specific rules after (below) the general rules.

**Why `/CODEOWNERS` requires `@lead-engineer` approval?**

CODEOWNERS is a security boundary definition. If any developer can modify CODEOWNERS, they can remove themselves from the review requirement for their own changes — defeating the entire control. The lead engineer being required to approve changes to CODEOWNERS prevents this.

---

## Deployment Freeze Windows: How Cron Syntax Works

```bash
# GitLab freeze window uses standard cron syntax:
# ┌─ minute (0-59)
# │ ┌─ hour (0-23)
# │ │ ┌─ day of month (1-31)
# │ │ │ ┌─ month (1-12)
# │ │ │ │ ┌─ day of week (0-7, 0 and 7 = Sunday)
# │ │ │ │ │
  0 0 * * 5    # Friday midnight
  0 8 * * 1    # Monday 8 AM

# Freeze window: No deployments from Friday midnight to Monday 8 AM
```

**What freeze windows affect:**
- All `deploy` stage jobs targeting a protected environment are automatically blocked
- Non-production environment deploys are NOT affected (staging can deploy during freeze)
- Manual jobs targeting production environment will fail with "Deployment is frozen"

**What freeze windows do NOT prevent:**
- Hotfix via creating a separate pipeline with `when: manual` and someone with the right role overriding the freeze — this is intentional. True emergencies can override, but it requires a deliberate action.

---

## Rollback Workflow (Answer to Exit Check Question 3)

When a post-deployment incident alert fires:

1. **In GitLab UI:** `Deployments → Environments → production → [find failed deployment] → Re-deploy [previous successful deployment]`

2. **What GitLab does internally:**
   - Creates a new deployment record for the previous image tag
   - Re-runs the deploy job from that pipeline with `CI_COMMIT_SHA` set to the previous commit
   - The `deploy.sh` script re-runs with the old image — Kubernetes does a rolling update back to the previous image
   - A new entry appears in the Deployment history with: "rollback by [user]", timestamp, previous SHA

3. **What this does NOT do automatically:**
   - Revert the source code commit (that requires a git revert)
   - Close the incident issue (someone must manually resolve)
   - Fix the root cause

The GitLab rollback is an **operational rollback** (the running code goes back to previous version). The code in the repository still has the broken commit. Follow up with a `git revert` and a new MR.

---

## Common Mistakes

| Mistake | Symptom | Fix |
|---|---|---|
| Protected environment with self-approval allowed | Single developer approves their own deploys | Enable "Approver cannot be deployer" |
| CODEOWNERS specific rules before catch-all | Specific rules ignored | Move specific rules below catch-all (later in file = higher priority) |
| Runner tagged `self-hosted` but job has no tag | Jobs queue but never run | Add `tags: [self-hosted]` to the job OR set `run-untagged: true` on the runner |
| No job timeout | A hung test job runs forever, exhausting minutes | Set `timeout: 30 minutes` on every job |
| Freeze window stops a hotfix | Cannot deploy during incident | Temporarily disable freeze via Group/Project Settings → CI/CD |
