# Trainer Notes — Module 03: Enterprise DevOps & Analytics

> **Duration:** 90 minutes  
> **Pre-session action:** Verify your Duo Pro/Enterprise seat is assigned and VS Code extension is working.  
> **Goal:** Students understand DORA metrics and have a pipeline producing Deployment Frequency data. Duo demo is live and interactive.

---

## Pre-Session Setup

### Verify GitLab Duo Access

Before the session, confirm you can demo Duo:

1. Group → **Settings** → **GitLab Duo** — check that Duo features are enabled
2. Your user avatar (top right) → **Your work** → **GitLab Duo** — check your seat is assigned
3. Open VS Code → open a `.js` file → type a comment and wait 2 seconds → a greyed-out suggestion should appear
4. If no suggestion appears: VS Code → Command Palette (`Ctrl+Shift+P`) → "GitLab: Authenticate" → follow the token setup

**If Duo is not available on your GitLab instance:**
This is possible if your organization has a Self-Managed GitLab instance on an older version, or Duo seats haven't been provisioned. Fallback: show screenshots of Duo suggestions (available in GitLab's documentation at `docs.gitlab.com/ee/user/gitlab_duo/`) and describe what students would see. The DORA and VSA labs don't require Duo and should proceed normally.

### Pre-run the DORA-enabled pipeline

The DORA Deployment Frequency metric only shows data after a pipeline has successfully deployed to an environment named `production`. Do this on your demo project during lunch:

1. Copy `solutions/03-enterprise-devops-analytics/.gitlab-ci.yml` to your demo project
2. Push and let the pipeline run — it will deploy to `staging` automatically and `production` manually
3. Manually trigger the production deploy (click the play button on the deploy-production job)
4. After it succeeds, navigate to **Project → Analyze → CI/CD Analytics → DORA Metrics**
5. Confirm you see a bar in the Deployment Frequency chart

This takes 5–10 minutes. Have it running while students are on break.

---

## Opening the Session (3 min)

Ask students: *"How often does your team deploy to production?"*

Collect answers. Write the numbers on the board. Then show the DORA tier benchmarks from the solution notes:

- Elite: multiple times per day
- High: weekly
- Medium: monthly
- Low: every 6+ months

*"Every person here has a number. That number puts you somewhere on this chart. The research behind DORA (by Google's DevOps Research and Assessment team) found that elite performers are not twice as good as medium performers — they're 10–100x better across all four metrics. And the metrics reinforce each other: deploy more frequently → smaller changes → fewer failures → faster recovery. Improvement is compounding."*

---

## Section 3.1 — GitLab Duo

### Explaining the AI Architecture (Don't Skip This)

Students will ask "Is my code being sent to OpenAI?" Say this clearly:

*"GitLab Duo uses models including Anthropic's Claude for some features. Your code is not used to train the models. When you trigger a Code Suggestion, GitLab sends a snippet of your current file (not the whole repository) to the model for inference. GitLab's privacy policy commits to not using customer code for training.*

*For self-managed GitLab instances in air-gapped environments (like government or classified infrastructure), GitLab 17+ supports 'Self-Hosted Models' — the AI model runs inside your own infrastructure. No data leaves your network.*

*For this training, we're on GitLab.com — data goes to GitLab's cloud AI infrastructure, which in turn uses cloud model providers."*

### Lab 3.1a — Enabling Duo (Group-Level Steps)

**Exact steps (not just the UI path):**

1. Navigate to your **Group** (click group name in breadcrumb)
2. Left sidebar → **Settings** → scroll down to → **GitLab Duo**
3. Toggle **"Enable GitLab Duo features for this group"** → ON
4. Click **Save changes**
5. To assign seats: **Settings** → **GitLab Duo** → **Seat assignment** → select users → **Assign Duo Pro**

**If students can't see the GitLab Duo settings:**
- They may not have Owner or Maintainer role in the group — they need at least Maintainer to access group settings
- OR: the instance hasn't been upgraded to a version that includes Duo (requires GitLab 16.x+)

### Lab 3.1b — Code Suggestions Demo

**Live demo script:**

1. Open VS Code → open `app/payments/payment.js` in the sample project
2. Go to the end of the file, after the `validateCurrency` function
3. Type this comment (slowly, so students can see):
   ```javascript
   // Validate that payment amount doesn't exceed daily limit of $10,000
   ```
4. Press Enter and wait 2–3 seconds
5. A greyed-out suggestion should appear — accept it with `Tab`

**What to say while waiting for the suggestion:**
*"Notice: I didn't describe how to implement this. I described what it should do. Duo is reading the existing functions in this file — it sees `processPayment` and `VALID_CURRENCIES` — and using that context to suggest an implementation that matches the code style."*

**If no suggestion appears:** Check the GitLab icon in the VS Code status bar (bottom) — it should show a checkmark. If it shows a warning icon, re-authenticate.

**The most important thing to say about Code Suggestions:**
*"This is a productivity tool, not a trust tool. Always read what Duo suggests before pressing Tab. It may use an API that doesn't exist, suggest a pattern that conflicts with your codebase's conventions, or introduce a subtle bug. Use it to move faster, not to move blindly."*

### Lab 3.1c — Duo Chat

**Run this as a live group exercise — you demo, students follow:**

**Exercise 1 — From a Merge Request:**
1. Open any MR in your demo project
2. Bottom-right corner → click the Duo Chat icon (purple speech bubble)
3. Type: *"Summarize the changes in this MR"*
4. Show students the response

**Say:** *"Notice Duo has context about this MR — it can see the diff. If I asked this from a random page not related to the MR, Duo would say it doesn't have context. The context comes from the GitLab page you're viewing, not from some abstract project knowledge."*

**Exercise 2 — From a pipeline failure:**
1. Intentionally create a failing pipeline: add a typo to `.gitlab-ci.yml` like `scriptx:` instead of `script:`
2. Push and let it fail
3. Open the failed job log
4. Open Duo Chat → type: *"Why did this pipeline job fail?"*

**Say:** *"This is where Duo becomes genuinely useful for junior engineers. Instead of reading a dense log file, they can ask in plain English and get a diagnosis."*

**Exercise 3 — From a vulnerability:**
1. Navigate to Secure → Vulnerability Report → open the SQL injection finding
2. Open Duo Chat → type: *"Explain this SQL injection vulnerability and how to fix it"*
3. Then click **"Explain with AI"** on the vulnerability page (different feature, same model)

**Say:** *"Notice two different entry points: Duo Chat (conversational) and the Explain/Remediate buttons (structured feature). Both use AI but are optimized differently. The vulnerability-specific buttons have more context about the specific CVE."*

---

## Section 3.2 — DORA Metrics

### Teaching DORA (The Analogy That Works)

*"Think of a hospital emergency room. Two metrics: how often a patient arrives (admission rate) and how quickly they're treated and discharged (lead time). If patients arrive frequently but stay for days, the system is overloaded. If patients arrive rarely but leave quickly, the system is underutilized.*

*DORA metrics work the same way for software: Deployment Frequency = how often you ship. Lead Time = how quickly a commit becomes production code. Change Failure Rate = how often you break the ER when admitting a patient. Time to Restore = how quickly you can help a patient who was harmed by a mistake.*

*Elite teams deploy many small changes frequently, each with low risk. They're the ER that admits 200 minor cases per day and clears them in 30 minutes each, vs. the one that admits 5 major cases per week and each takes 3 days to resolve."*

### Lab 3.2 — Configuring the Production Environment

**The critical YAML:**
```yaml
deploy-production:
  environment:
    name: production    # Must be EXACTLY this string, lowercase
```

**Write on the board (or slide):**
> `name: production` ← NOT `prod`, NOT `Production`, NOT `live`

*"This is the single most important string in the DORA configuration. GitLab's analytics engine is hardcoded to look for an environment named 'production' (all lowercase, no spaces) when calculating Deployment Frequency and Lead Time. If you name it anything else, GitLab won't count it. This is not documented prominently — it's one of those things you only learn by wondering why DORA shows 0."*

**What to do after the pipeline runs:**

1. Navigate to **Project → Analyze → CI/CD Analytics**
2. Click the **DORA Metrics** tab
3. Select **Last 30 days** in the date range
4. If you see a bar in Deployment Frequency: success — the environment name was correct
5. If you see 0 after 2 minutes: check the deploy job succeeded (green checkmark in pipeline) AND check the exact environment name

**Group-level DORA (for organizations with multiple projects):**
Navigate to **Group → Analyze → CI/CD Analytics** — this aggregates deployment frequency across all projects in the group. This is what a VP of Engineering would look at to see overall delivery performance.

---

## Section 3.3 — Productivity Analytics

### The Ethical Use Discussion (Trainer-Led — 10 min)

This is one of the most important discussions in the day. Don't rush it. Suggested facilitation:

**Open with:** *"GitLab shows you MR throughput (merge requests merged per developer per week), commit frequency, and review time per developer. This data is visible to group owners. My question to you: should this be used for performance reviews?"*

Let students debate for 2–3 minutes. You'll get a mix of "yes, it's objective data" and "no, it's too narrow." Then:

**Make these four points:**

**Point 1 — Task size problem:** *"A developer who merges 1 MR this week that rewrites 3,000 lines of authentication code has done more work than one who merges 10 MRs each adding a README line. MR count measures merge events, not value."*

**Point 2 — Invisible work:** *"A senior developer who spends the week reviewing 15 MRs, answering 40 questions in Slack, and designing the architecture for next quarter's feature produces enormous value. Their MR count this week: 0. Is that person underperforming?"*

**Point 3 — Goodhart's Law:** *"When a measure becomes a target, it ceases to be a good measure. If you tell developers you're measuring MR count, the rational response is to split every change into tiny MRs. Your metric goes up; your codebase gets worse. This is Goodhart's Law."*

**Point 4 — The correct use:** *"Use this data at the team level, over time. 'Our team's MR throughput dropped from 20/week to 8/week in November — what happened?' That's a valid question. 'Developer X has a lower count than Developer Y this week' — that's not a valid performance comparison."*

---

## Section 3.4 — Free Guest Users

**Quick demo (5 min):**

1. Group → **Members** → **Invite members**
2. Enter a colleague's email → Role: **Guest** → set expiry to today
3. Show the student what they could see: Epics, Issues, Roadmap, Pipeline status
4. Show what they can't see: Code, Settings, MR diffs (unless project is public)

**The business case:**
*"In a consulting or agency setting, you have clients who need to see project status but should not have access to your source code. Guest users solve this: they can see the Epic roadmap, issue status, and pipeline results but can't touch the code. And with Ultimate, Guest users don't consume paid seats — they're free."*

---

## Answer Keys — Exit Check Questions

### Question 1 (Level 2)
*"How does GitLab calculate Lead Time for Changes? Two timestamps? What entity must exist?"*

**Answer:** GitLab calculates Lead Time as: `production_deployment_timestamp − first_commit_authored_timestamp`. 

The two timestamps:
1. **When the first commit in the change was authored** (the `git commit` timestamp, not the `git push` timestamp — if a developer commits locally for 2 days before pushing, those 2 days count)
2. **When the pipeline that deployed to the `production` environment succeeded**

The GitLab entity that must exist: **a CI/CD pipeline with `environment: name: production` (exact case, lowercase).** Without this, GitLab has no "deployment to production" event to record the second timestamp. Lead Time will show as 0 or undefined.

---

### Question 2 (Level 3)
*"Deployment Frequency = 1/week. Lead Time = 3 days. VSA shows 'Review to Merge' = 2.5 days median. One intervention?"*

**Answer:** Reduce code review cycle time. Here's why this is the single highest-leverage intervention:

- 2.5 days of review out of 3 days total = 83% of lead time is review wait
- Cutting review time from 2.5 to 0.5 days reduces total lead time from 3 days to 1 day (67% improvement)
- Faster review also enables more frequent deployments: instead of one weekly batch deploy containing all the week's merged MRs, each MR can be deployed shortly after it merges

**Specific action:** Implement a review SLA — "first review comment within 4 business hours of MR submission." Monitor via Productivity Analytics. Set up Slack notifications for unreviewed MRs older than 4 hours.

**What NOT to say:** "We need to hire more developers." More developers doesn't help if the bottleneck is review throughput of existing reviewers.

---

### Question 3 (Level 4)
*"CTO wants Productivity Analytics to identify underperforming developers. Make the case against."*

**Answer:** (Full argument using the data model)

MR throughput measures discrete merge events. Here is where it fails as a performance proxy:

**Task size normalization failure:** MR count doesn't account for complexity. 1 security refactor MR ≠ 1 README update MR. The metric gives both equal weight.

**Invisible value problem:** Code review, architecture design, mentoring, and documentation don't produce MRs. A principal engineer who reviews 15 MRs per week and architects a system that saves the team 6 months of work appears unproductive in MR count.

**Incentive distortion (Goodhart's Law):** If developers know this is a performance metric, they'll optimize for it. They'll submit smaller MRs, merge more frequently, and split work artificially. MR count goes up; code quality goes down. The measurement destroys what it was measuring.

**Context variation:** A developer migrating a 3-month infrastructure project won't have many MRs until it's complete. Measuring them weekly makes the slowest phase look like underperformance.

**What to say to the CTO:** "Productivity Analytics is best used for team-level trend analysis — 'is our team merging more or less than last quarter?' — not for individual comparison. If you're concerned about individual performance, the right tool is direct observation, code review quality, and 1:1 conversations — not merge count."

---

## Timing Guide

| Section | Time |
|---|---|
| Pain + two root causes | 5 min |
| Section 3.1 (Duo + mechanism) | 20 min |
| Lab 3.1b (Code Suggestions live demo) | 10 min |
| Lab 3.1c (Duo Chat exercises) | 10 min |
| Lab 3.1d (Vulnerability Explanation) | 5 min |
| Section 3.2 (DORA + lab) | 20 min |
| Section 3.3 (Productivity + ethical discussion) | 10 min |
| Section 3.4 (Guest Users) | 5 min |
| Exit Check | 5 min |
| **Total** | **90 min** |

---

## Common Student Questions

**"Can GitLab Duo access other repositories we have?"**
> No. Duo's context is scoped to the current GitLab page you're viewing. In VS Code, it reads the currently open file and its imports. It does not crawl your entire GitLab instance or organization's codebase.

**"Is Duo Chat the same as ChatGPT?"**
> Different product, similar concept. Duo Chat uses models (including Anthropic Claude) via GitLab's AI gateway. The key difference: Duo Chat has context about your specific GitLab work items — it can read your current MR, issue, or pipeline log. A generic ChatGPT session has none of that context. Also: GitLab's terms include data privacy commitments that a public ChatGPT session does not.

**"If DORA metrics can be gamed (artificially high deployment frequency), are they useless?"**
> Any metric can be gamed if you optimize for the metric itself instead of the underlying goal. DORA metrics are most useful when looked at together: if you inflate deployment frequency by deploying trivially small changes, your Change Failure Rate will go up (because you're deploying more often with the same quality controls). The four metrics check each other. Track all four, not just the one that looks good.
