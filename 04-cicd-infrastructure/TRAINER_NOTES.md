# Trainer Notes — Module 04: CI/CD & Infrastructure

> **Duration:** 75 minutes  
> **Pre-session action:** Configure a Protected Environment on your demo project before the session.  
> **Goal:** Students have a pipeline with caching, a protected production environment requiring approval, and CODEOWNERS enforced on auth/payments code.

---

## Pre-Session Setup

### 1. Configure Protected Environment on Demo Project

You'll demo the approval flow live. Set it up first so you can show it working:

1. Demo project → **Settings** → **CI/CD** → scroll to **Protected environments** → **Protect an environment**
2. Environment name: `production`
3. Allowed to deploy: **Maintainers**
4. Click **Add approval rules** → Required approvals: `1` → Approvers: select your username → save
5. Check **Approver cannot be the deployer** (for production; for demo you may need to uncheck this since you'll be both deployer and approver)
6. Click **Protect**

**Verify it works:** Trigger your pipeline → the `deploy-production` job should show a "blocked" state (blue pause icon, not red failure icon) and say "Waiting for approval."

### 2. Prepare a CODEOWNERS Demo

In your demo project, commit `solutions/04-cicd-infrastructure/CODEOWNERS` so you can show what a complete CODEOWNERS file looks like and how it affects MR approvals.

---

## The Pain Scenario (5 min)

List the four failure stories from the README on a slide/board and ask students which ones have happened in their organization. Almost always, at least one person has experienced a junior developer approving their own MR, or a Friday night deploy that broke production.

*"CI/CD without governance is like a motorway without lane markings. The road is fast — but nothing stops anyone from drifting into oncoming traffic. Today we add the lane markings: approval gates, code ownership, deployment freeze windows."*

---

## Section 4.1 — Runner Architecture

### The Polling Explanation (Don't Skip This)

Students often wonder: "How does the runner know there's work to do?" Draw this on a whiteboard:

```
Runner (on your server)
    │
    Every 3 seconds: "GitLab, do you have a job for me?"
    │
    GitLab: "Yes! Here it is." OR "No, check back soon."
    │
Runner: downloads job, runs it, sends logs back, reports done
```

*"The runner is always the one asking — GitLab never pushes a job to a runner. This is intentional: it means runners can be behind a firewall (they call OUT to GitLab.com, not the other way around). Your runner in a locked-down corporate network can execute jobs without opening any inbound firewall ports."*

### The Minute Budget Math

Write these on the board:

| Runner type | Multiplier | Cost of 1 real hour |
|---|---|---|
| Linux small | 1x | 60 minutes |
| Linux medium | 2x | 120 minutes |
| macOS | 25x | **1,500 minutes** |

*"This is why macOS runners are dangerous. If you accidentally run a Linux-compatible job on a macOS runner, that job costs 25 times as many minutes. I've seen teams exhaust their entire monthly budget in two days because a pipeline accidentally used a macOS runner for unit tests. Always explicitly tag your jobs with the runner type they need."*

---

## Lab 4.1 — Minute Budget and Caching

### Cache Configuration (Walk Through the YAML Carefully)

This is the first time students see the `cache:` key with `key: files:`. Explain each part:

```yaml
cache:
  key:
    files:
      - package-lock.json     # Cache INVALIDATES when this file changes
  paths:
    - .npm/
    - node_modules/
```

*"The cache key is a fingerprint of `package-lock.json`. When you add a new npm package, `package-lock.json` changes. The fingerprint changes. The cache is invalidated. The next job downloads fresh dependencies. If `package-lock.json` doesn't change, the cache is reused and the job skips downloading — saving 30–60 seconds per job."*

### `interruptible: true` — What It Does

*"If a developer pushes 3 commits to the same MR branch in quick succession (happens when fixing a typo, then another typo), GitLab will try to run a pipeline for each commit. Without `interruptible: true`, all three pipelines queue up and consume minutes sequentially. With `interruptible: true`, when commit 2 starts, commit 1's pipeline is cancelled. When commit 3 starts, commit 2's pipeline is cancelled. You only pay for the last one. This is especially valuable for long-running test jobs."*

---

## Lab 4.2 — Protected Environments

### Setting Up the Protection (Step by Step with Exact UI Path)

Many students will find the Protected Environments setting in the wrong place. It's in the PROJECT settings, not group settings:

**Exact path:** `Your project → Settings → CI/CD → (scroll down) → Protected environments → Protect an environment`

Walk students through it:

1. Type `production` in the **Environment name** field (auto-complete should appear if you've already deployed to production)
2. **Allowed to deploy:** Select "Maintainers" (this means only Maintainers can trigger the deploy job)
3. Click **Add approval rules**
4. **Required approvals:** `1`
5. **Approvers:** Click the dropdown → select your username or "Maintainers"
6. **Approver cannot be the deployer:** Check this for real use; uncheck it for solo training
7. Click **Save**

**What the "blocked" state looks like:**
When a pipeline reaches the `deploy-production` job and the environment is protected, the job shows a **blue pause/clock icon** — this means it's waiting for approval, NOT that it failed. Students who see this for the first time often think the job failed.

**Finding the approval queue:**
`Your project → Deployments → Environments → production → Pending approvals`

Or: directly from the pipeline view, click the blocked job → there's an "Approve" button.

### The Approval Flow (Demo Live on Screen)

1. Push a commit to `main`
2. Watch the pipeline: `unit-tests → security → build → deploy-staging` all run automatically
3. `deploy-production` shows blue clock icon — "Waiting for approval"
4. Click the job → show students the approval screen with: commit SHA, who triggered it, approval button
5. Click **Approve** — the job starts
6. Navigate to **Deployments → Environments → production** — show the deployment record with your approval listed

**What to say:** *"Notice: this deployment record is immutable. It shows who triggered the deploy, who approved it, when approval happened, and which commit was deployed. This is your SOC2/ISO 27001 change management audit trail. You don't need a separate compliance spreadsheet — GitLab generated it automatically."*

### The 2 AM Emergency Scenario

Say: *"I'm going to give you a scenario. A critical production outage. 2 AM. You need to deploy a hotfix immediately. The only authorized approver is asleep and not answering their phone. What do you do?"*

Let students suggest options, then work through them:

**Option 1: Wake the approver.** This is correct for truly critical outages. On-call means on-call. The approval exists for a reason — circumventing it should be exceptional.

**Option 2: Temporarily change the protection settings.** A group Owner can go to Protected Environments settings and either: (a) add a second emergency approver who IS awake, or (b) temporarily allow self-approval. Deploy. Then immediately revert the setting. Write an incident issue documenting why this exception was necessary.

**Option 3: Roll back instead of deploying forward.** If the current broken state came from a recent deployment, rolling back to the previous deployment doesn't trigger the protected environment gate (it's the same mechanism but often allowed for rollbacks). Check your organization's policy.

**Option 4: Deploy outside GitLab.** Run the deployment commands directly on the server or via kubectl. No audit trail, no pipeline, no rollback mechanism. Last resort.

**Key lesson:** *"The lesson here is architecture, not procedure: always have at least 2 authorized approvers, and ensure your on-call schedule includes someone with approval authority 24/7. Single points of failure in your approval chain are just as dangerous as single points of failure in your infrastructure."*

### Deployment Freeze Windows — Cron Syntax

Students unfamiliar with cron syntax will be lost. Write the syntax structure on the board:

```
┌─ minute   (0-59)
│ ┌─ hour    (0-23)
│ │ ┌─ day of month (1-31)
│ │ │ ┌─ month (1-12)
│ │ │ │ ┌─ day of week (0=Sunday, 1=Mon ... 5=Fri, 6=Sat, 7=Sunday)
│ │ │ │ │
0 0 * * 5     = Every Friday at midnight (start of freeze)
0 8 * * 1     = Every Monday at 8 AM (end of freeze)
```

*"The freeze window is: start cron to end cron. Any deployment between Friday midnight and Monday 8 AM will fail automatically with a clear error message. If you have a critical hotfix during a freeze: an admin can temporarily disable the freeze in Settings → CI/CD → Deployment freeze."*

---

## Lab 4.3 — MR Approval Rules

### CODEOWNERS: The Bottom-to-Top Rule

**This is the most confusing part of the CODEOWNERS lab.** Write on the board:

```
CODEOWNERS is read BOTTOM TO TOP
The LAST matching rule WINS.

File: /app/auth/login.js

Rule 1 (top): *   → @engineering-team
Rule 2 (bottom): /app/auth/** → @security-team @engineering-team

Which rule wins? Rule 2 (bottom). @security-team AND @engineering-team required.
```

*"If you write your specific rules at the top and your catch-all at the bottom, the catch-all will override everything else. Always put specific rules below the catch-all."*

### Why the CODEOWNERS File Itself Needs Special Protection

*"If any developer can modify CODEOWNERS, they can remove themselves from the review requirement for their own code changes. Imagine a developer who adds a backdoor to `app/auth/login.js` — they could also modify CODEOWNERS to remove the security review requirement for that file, then open an MR and approve it themselves. To prevent this: CODEOWNERS is owned by the lead engineer. Any change to CODEOWNERS requires their approval."*

### Enabling Code Owner Approval Enforcement

**Two steps required — students often do only one:**

**Step 1:** The CODEOWNERS file exists in the repo root on the default branch.

**Step 2:** Enable enforcement in project settings:
`Project → Settings → Merge Requests → scroll to "Merge request approvals" → check "Require approval from code owners"`

Without Step 2, the CODEOWNERS file is purely informational — GitLab shows who the owners are but doesn't block merges without their approval.

---

## Section 4.4 — Full Production Pipeline Walkthrough

Don't have students build this from scratch — they've been building it incrementally through the day. Instead, show `solutions/04-cicd-infrastructure/.gitlab-ci.yml` and walk through it as a "here's everything together" summary:

*"This pipeline has every component we've built today: caching (saves 30–60s per job), interruptible (cancels stale pipelines), security scanners, DAST after staging deploy, and a manual production deploy that requires Protected Environment approval. This is a production-grade template. For your own team, you'd replace the deploy script with your actual deployment method — Kubernetes, Helm, SSH, whatever you use."*

---

## Answer Keys — Exit Check Questions

### Question 1 (Level 2)
*"How does a GitLab Runner know a job is available? Describe the polling mechanism."*

**Answer:** GitLab Runners use a **pull-based polling model**. Every 3 seconds, each registered runner sends a `GET /api/v4/jobs/request` request to the GitLab coordinator. The request includes the runner's authentication token and its configured tags. The coordinator checks if any queued jobs match the runner's tags. If a match exists, the coordinator returns the complete job payload (script commands, Docker image to use, environment variables, artifact configuration). The runner downloads it, executes the script in an isolated environment (Docker container, Kubernetes pod, or shell process depending on the executor), streams logs back to GitLab in real-time, uploads any artifacts on completion, and reports the final status (success, failure, or cancelled). If no matching job exists, the coordinator returns an empty response and the runner waits 3 seconds before trying again.

---

### Question 2 (Level 3)
*"Protected environment, one authorized approver, 2 AM, approver asleep and unreachable. What are your options?"*

**Answer:**

**Option A — Escalate:** Call the approver. 2 AM production outage is exactly when on-call exists. If unreachable, escalate to their manager or a backup. Cost: delay, interrupted sleep. This is the right first step.

**Option B — Change the protection settings temporarily:** A Group Owner can immediately modify the Protected Environment settings — add a second approver (any online Maintainer), or temporarily allow self-approval. Deploy the hotfix. Immediately restore the original settings. Create an incident issue documenting: what time you changed the setting, why, what you deployed, and when you restored it. Cost: requires a Group Owner to be reachable; creates a documented exception.

**Option C — Roll back instead of patching:** If the current production state was broken by a recent deployment, rolling back to the previous deployment doesn't introduce new code. The previous deployment's approval already exists in the audit trail. Cost: doesn't fix the root cause, just reverses the breaking change.

**Option D — Bypass GitLab entirely:** Deploy directly via CLI (kubectl, ssh + docker run). Cost: no audit trail, no pipeline validation, no automatic rollback capability, compliance violation. Absolute last resort.

**The architectural lesson:** Single-approver setups are fragile. Always have at least 2 authorized approvers and ensure on-call rotation includes someone with deployment approval authority.

---

### Question 3 (Level 4)
*"Pipeline passes, deploy succeeds, 10 minutes later: incident alert. Walk through the rollback workflow."*

**Answer:** Step-by-step in GitLab:

1. **Navigate to the environment history:** `Project → Deployments → Environments → production` — you see a list of all deployments, most recent first
2. **Identify the previous stable deployment:** Find the one immediately before the current broken deployment (look for the last deployment with a "Success" status)
3. **Click "Re-deploy" on the previous deployment** — this creates a new pipeline run using the old commit's configuration and triggers the Protected Environment approval gate (approve it immediately)
4. **Set environment status to "Failing":** On the Environments page, click the health status indicator → set to "Failing" — this signals to your team and any monitoring that the environment is degraded
5. **Create an Incident issue:** `Project → Monitor → Incidents → Create incident` — document: time of failure, what was deployed, what broke, current mitigation status

**What GitLab does internally when you re-deploy:**
- Creates a new Deployment record pointing to the previous commit's image tag (`$CI_REGISTRY_IMAGE:<old-SHA>`)
- Runs the deploy job script from the old commit — `scripts/deploy.sh production` with the old image tag
- If using Kubernetes: `kubectl set image` rolls containers back to the old version (rolling update, no downtime)
- Updates the Environments page to show the previous version is running
- Records in the deployment history: "Rollback by [username] at [timestamp]"

**After rollback:**
- The source code repository still has the broken commit — do NOT revert git history (this removes audit trail)
- Instead: create a new branch, fix the root cause, open an MR, get it reviewed and approved, and deploy forward via the normal pipeline

---

## Timing Guide

| Section | Time |
|---|---|
| Pain scenario + root cause | 5 min |
| Section 4.1 (Runners + budget) | 15 min |
| Lab 4.1a+b (Usage + caching) | 10 min |
| Section 4.2 (Protected Environments + lab) | 20 min |
| Section 4.3 (Approval Rules + CODEOWNERS) | 15 min |
| Section 4.4 (Full pipeline walkthrough) | 5 min |
| Exit Check | 5 min |
| **Total** | **75 min** |

---

## Common Student Questions

**"What's the difference between 'Allowed to deploy' and 'Approvers' in Protected Environments?"**
> "Allowed to deploy" controls who can TRIGGER the deploy job (start the pipeline job). "Approvers" controls who must APPROVE the deployment before the job actually runs. A developer might be in neither list (they can't trigger or approve), in the approvers list only (they can approve but not trigger), or in both. In practice: Developers trigger deploys; Maintainers or senior engineers approve them.

**"Can I use CODEOWNERS in a GitLab group, not just a project?"**
> CODEOWNERS works at the project level only — it's read from the repository root. For group-level code ownership policies, use Compliance Frameworks (Module 01, Section 1.8) to inject required approval steps across all projects in the group.

**"What happens to a pending approval if the pipeline times out?"**
> The deploy job expires based on the job timeout setting (default: 1 hour in GitLab). After timeout, the deployment fails. Someone must retrigger the pipeline and go through the approval process again. This is another reason to have prompt notification → approval response in your on-call workflow.
