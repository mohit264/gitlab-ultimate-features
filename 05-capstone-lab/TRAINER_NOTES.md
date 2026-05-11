# Trainer Notes — Module 05: Capstone Lab

> **Duration:** 45 minutes (40 min independent work + 5 min Q&A briefing)  
> **Format:** Students work independently. No trainer assistance until the Q&A.  
> **Your role:** Circulate silently, observe blockers, note questions for Q&A.

---

## Before the Capstone Starts — Briefing Students (3 min)

Say: *"For the next 40 minutes, you're working independently. I will not answer questions during the lab — that's intentional. The struggle is part of the learning. If you're stuck, use the module READMEs as reference material. Use the GitLab documentation at docs.gitlab.com. Use Duo Chat if you have access.*

*After 40 minutes, we'll stop and go through the answers together in Q&A. I'll share the solution files at that point.*

*The goal is not to complete every task — it's to know which parts you understand well and which parts you need to review after today. If you get to Task 3 and can't figure it out, that's useful information — note what confused you and we'll cover it in Q&A."*

---

## What Success Looks Like Per Task

### Task 1 — Secure the Pipeline

**Student deliverables:**
- [ ] `.gitlab-ci.yml` includes all three security templates
- [ ] Pipeline shows 3 new security jobs: `semgrep-sast` (or similar), a dependency scanning job, a secret detection job
- [ ] Vulnerability Report shows at least one finding (the lodash CVE)
- [ ] An environment named exactly `production` exists in `Deployments → Environments`

**The filled-in blanks:**
```yaml
include:
  - template: Security/SAST.gitlab-ci.yml
  - template: Security/Dependency-Scanning.gitlab-ci.yml
  - template: Security/Secret-Detection.gitlab-ci.yml

deploy-production:
  environment:
    name: production        # ← must be exactly this
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
      when: manual          # ← manual because CISO requires human approval
```

**Common mistake:** Students write `name: prod` or `name: Production`. Gently point this out in Q&A without singling anyone out: "Check the exact string — GitLab DORA tracking is case-sensitive."

### Task 2 — Vulnerability Triage

**Student deliverables:**
- [ ] One vulnerability status is "Confirmed" (not just "Detected")
- [ ] A GitLab Issue exists and is linked to the vulnerability
- [ ] Issue has an assignee, due date, and remediation plan in the description

**If no vulnerabilities appear:** Their security pipeline may not have run yet, or the pipeline configuration is wrong. Check: did the security jobs appear in the pipeline (separate jobs named for the scanners)? If the pipeline only shows `unit-test` and `build`, the template includes didn't take effect — likely a YAML formatting error.

### Task 3 — Epic Roadmap

**Student deliverables:**
- [ ] Parent Epic "FinSecure Q3 Security Hardening" exists in the Group
- [ ] Two child Epics with the correct names and health status
- [ ] All 5 issues created and linked to child Epics
- [ ] Both child Epics visible on the Group Roadmap

**If Roadmap is empty:** The most common cause is missing dates on Epics. Quick check: Group → Plan → Epics — open each Epic and verify start and due dates are set.

### Task 4 — Deploy with Approval Controls

**Student deliverables:**
- [ ] `production` environment is Protected in Project → Settings → CI/CD
- [ ] `CODEOWNERS` file is committed to the repo root
- [ ] At least one pipeline run has shown the deploy-production job in a "blocked/waiting" state
- [ ] The deployment was approved and completed

**The self-approval problem:** The lab says "Approver cannot be the deployer: ✓" but in a solo environment, the student is both the deployer and the approver. For the lab: have them uncheck this restriction so they can complete the flow. During Q&A, explain that in production this restriction would prevent a developer from approving their own deployment.

### Task 5 — Verify DORA Metrics

**Student deliverables:**
- [ ] DORA Deployment Frequency shows at least 1 deployment (may be in "yesterday" section)
- [ ] A GitLab Issue titled "DORA Improvement Plan Q3" exists and is linked to an Epic

**If DORA shows 0:** The environment must be named exactly `production` (they may have made a typo in Task 1). The metric also takes 1–2 minutes to process after deployment. Tell them to wait 2 minutes and refresh.

---

## Circulating During the Lab

Walk the room every 5 minutes. Look at student screens — you can identify stuck students by:
- Their browser has been on the same page for 5+ minutes
- Their terminal shows git errors
- Their pipeline shows only old jobs (security jobs missing)

**When you see a blocker:** Don't give the answer. Say one of:
- "Check the module README for that section — what does the failure mode table say?"
- "What does the pipeline log say? Click the failing job."
- "Where are you stuck — at the YAML, at the GitLab UI, or at understanding what's being asked?"

If a student is clearly completely lost (not making any progress) after 15 minutes, it's okay to give a small hint. The capstone is not an exam — it's synthesis practice.

---

## Q&A Session (15 min)

### Opening the Q&A

Say: *"Time. Stop where you are. Put your laptops to the side — we'll come back to finish after Q&A if you want.*

*First: who completed all 5 tasks?" (Count hands)*  
*"Who got to Task 4?" (Count)*  
*"Who got stuck on Task 1 or 2?" (No judgement — this is useful to know)*

*"That distribution is completely normal. Tasks 1 and 3 are the mechanical parts — getting the YAML right, building the hierarchy. Tasks 2, 4, and 5 require you to understand why you're doing each step, not just how to click through it. That's what we're going to cover now."*

### Walk Through the Solutions

Share `solutions/05-capstone-lab/SOLUTION_NOTES.md` on screen. Walk through each answer:

**Task 1 blanks:**
- Environment name `production`: explain DORA tracking
- `when: manual`: explain the CISO requirement — human approval before every production deploy

**Task 2:**
- Explain the Confirmed → Create Issue → Link flow
- Why confirm before creating an issue (see Solution Notes)

**Task 3:**
- Show your pre-created Epic hierarchy from the demo
- Explain On track vs. Needs attention health status distinction

**Task 4:**
- Walk through Protected Environment settings live on your demo project
- Show the approval audit trail in Deployments → Environments → production

**Task 5:**
- Show DORA metrics in Analyze → CI/CD Analytics
- Read the reflection question aloud and ask 2–3 students for their answers before giving the model answer

---

## Answer Guide for the Capstone Reflection Question

**Question:** *"Your Deployment Frequency shows 1 deployment today. What would you need to change to move from 1/week to 5/day without compromising the security controls you just configured?"*

**Model answer (share this after students respond):**

*"Five deployments per day with security controls intact requires:*

*1. Smaller changes — instead of batching a week's work into one deploy, each feature and bug fix gets its own MR and is deployed immediately after merging. Smaller changes = lower risk per deployment.*

*2. Feature flags — deploy code that isn't visible yet. The deployment happens (DORA counts it), but users don't see the feature until you toggle the flag. This decouples 'deploy' from 'release' so you can deploy frequently without every deployment being visible to customers.*

*3. Faster approvals — the Protected Environment gate stays. But with Slack notifications set up, an approval can happen in 2 minutes instead of 2 hours. The control doesn't change; the response time to it does.*

*4. Trusted pipeline as the reviewer — as your test coverage and scanner coverage grows, the pipeline becomes a trusted first reviewer. Humans approve based on pipeline output rather than re-reading every line of code for every MR.*

*The key insight: security controls and deployment frequency are not opposed. They are both improved by smaller, more frequent, better-tested changes."*

---

## Q&A Discussion Questions — Answer Guide

### "If your company already has Snyk for security scanning, how would you integrate it with GitLab?"

**Answer:**

Option A — GitLab + Snyk together (both run): GitLab has a native Snyk integration (`Project → Settings → Integrations → Snyk`). When configured, Snyk results are imported into GitLab's Vulnerability Report alongside GitLab's own scan results. You see findings from both tools in one dashboard.

Option B — Replace GitLab scanners with Snyk output: Configure your CI job to run the Snyk CLI, output results as GitLab-compatible JSON, and publish it as a GitLab security artifact. This gives you Snyk's rules in GitLab's interface without running both.

Option C — Keep Snyk separate: Some organizations prefer to keep their security tooling vendor-independent. In this case, GitLab shows only its own scan results; Snyk runs separately with its own dashboard. Less integration, but simpler to manage.

For most teams that already have Snyk: Option A (use the native integration) is lowest friction. You get richer Snyk results AND GitLab's scanning as a second opinion.

---

### "GitLab can scan for vulnerabilities — but it can't fix your developers' knowledge gaps. What's the organizational change that makes DevSecOps actually work?"

**Answer:**

The scanner tells you what's broken. The scanner doesn't teach developers not to write SQL injection. Two organizational changes that actually close knowledge gaps:

1. **Make the vulnerability feedback immediate and contextual.** The MR security widget shows findings before merge — the developer sees the issue while they still have the code in their head. Pair this with Duo's "Explain with AI" button so the developer understands WHY the code is vulnerable, not just THAT it is. Learning happens at the moment of feedback.

2. **Make security a team responsibility, not a security team responsibility.** In organizations where DevSecOps fails, "security" means "the security team reviews code before production." This bottleneck doesn't scale and creates adversarial dynamics. DevSecOps works when developers treat security findings the same way they treat failing unit tests: something to fix before merge, not something to escalate.

The cultural shift: security findings are not incidents — they're test failures. Fix them in the development workflow, not in an emergency response process.

---

### "Can DORA metrics be pulled into an external dashboard like Grafana?"

**Answer:**

Yes. GitLab provides a DORA Metrics API:
```
GET /groups/:id/dora/metrics?metric=deployment_frequency&start_date=...&end_date=...
```

You can query this API from Grafana using the JSON API datasource plugin. Steps:
1. Create a Personal Access Token with `read_api` scope
2. Configure Grafana JSON API datasource pointing to `https://gitlab.com`
3. Use the DORA API endpoint as your data source
4. Build panels for each of the four metrics

GitLab also has an official Grafana dashboard template available in the GitLab handbook. Many organizations use this to put DORA metrics on engineering leadership dashboards alongside infrastructure metrics from Prometheus.

---

## Capstone Review Checklist — How to Evaluate

At the end of the day (or if time permits, before Q&A), share the checklist from the README and ask students to self-assess:

```
[ ] SAST, Dependency Scanning, Secret Detection in pipeline
[ ] At least one vulnerability confirmed + linked issue
[ ] Multi-level Epic hierarchy with health status
[ ] Both Epics on Group Roadmap
[ ] Production environment protected with approval
[ ] CODEOWNERS committed and enforced
[ ] At least one approved deployment
[ ] DORA Deployment Frequency > 0
[ ] DORA Improvement Plan issue linked to Epic
```

For items they couldn't complete: these are the topics to review in self-study after the training. The `solutions/` folder has the complete implementations.

---

## After the Training — What to Leave Students With

**Share at the end of Q&A:**

1. The URL to the `solutions/` folder so they can study the complete implementations
2. The list of GitLab certifications from the capstone README (GitLab Certified Associate is a good starting point)
3. The self-study resource links from the capstone README
4. The Labs to Run in Your Own Environment list — 5 concrete next steps they can do tomorrow

**The one-sentence takeaway to end on:**

*"GitLab Ultimate is one integrated platform. The value you got today from security scanning, portfolio planning, DORA metrics, and approval gates — that's not five tools talking to each other. That's one tool. And the next time someone asks you 'what's the status of the Customer Portal initiative?' — the answer is one click, not two days."*

---

## Timing Guide

| Activity | Time |
|---|---|
| Briefing + scenario read | 5 min |
| Independent work (Tasks 1–5) | 35 min |
| Trainer briefs Q&A format | 2 min |
| Walk through solutions + Q&A | 13 min |
| Close + next steps | 5 min |
| **Total** | **60 min** (with buffer — session is scheduled for 45) |
