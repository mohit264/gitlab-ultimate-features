# Module 03 — Enterprise DevOps & Analytics

> **Duration:** 90 minutes  
> **Pillars covered:** GitLab Duo (AI features) · Code Suggestions · Value Stream Analytics · DORA Metrics · Productivity Analytics · Free Guest User Model

---

## The Pain (Start Here)

An engineering organization of 200 developers ships 3 releases per year. A competitor ships 300 times per year. Both organizations have competent engineers. The difference is not talent — it is **measurement, feedback loops, and tooling acceleration**.

Without measurement: you can't improve what you can't see.  
Without AI assistance: developers spend 30–40% of time on boilerplate, documentation, and context-switching.

### Root Cause

Two separate problems:

1. **Measurement gap:** Delivery metrics (deployment frequency, lead time, failure rate) were either not collected or required expensive custom instrumentation. Organizations made decisions about engineering performance without data.

2. **Cognitive load gap:** Developers hold too much context in their heads — syntax, API shapes, security patterns, test structures. AI assistance reduces this tax.

---

## Section 3.1 — GitLab Duo (AI Features)

### What is GitLab Duo?

GitLab Duo is the **suite of AI-powered features** embedded directly into GitLab's interface and IDE extensions. It is not a chat sidebar bolted on — it has context about your code, your MRs, your pipeline failures, and your security findings.

### Core Mechanism

GitLab Duo uses models (including Anthropic's Claude and other providers depending on the feature) through GitLab's AI abstraction layer. **Your code is not used to train the models.** Prompts are context-enriched by GitLab with:
- File contents
- Git history
- Issue descriptions
- Pipeline logs
- Vulnerability details

```
Developer triggers Duo feature
        │
        ▼
GitLab constructs enriched prompt
  [System context: project, language, file, recent changes]
  [User request: "explain this", "fix this vulnerability", etc.]
        │
        ▼
  LLM generates response
        │
        ▼
  Response rendered in GitLab UI or IDE
        │
        ▼
  Developer accepts / modifies / rejects
```

### Lab 3.1a — Enable GitLab Duo

**Group-level:**
1. Group → **Settings** → **GitLab Duo** → Enable Duo features
2. Assign Duo Pro or Duo Enterprise seats to users

**IDE Setup (VS Code):**
```bash
# Install GitLab Workflow extension
code --install-extension gitlab.gitlab-workflow

# Configure:
# VS Code → Settings → GitLab: Instance URL → https://gitlab.com
# VS Code → Settings → GitLab: Token → your Personal Access Token (api scope)
```

**Personal Access Token:**
1. GitLab → User Settings → Access Tokens
2. Name: "Duo IDE"
3. Scopes: `api`, `read_user`
4. Copy the token → paste into VS Code settings

---

### Lab 3.1b — Code Suggestions

Code Suggestions provides **inline, real-time code completions** as you type. It's context-aware: it reads the current file, imports, and function signatures.

**Try it:**
```javascript
// In VS Code with GitLab Workflow extension enabled
// Open any .js file in your project and type:

function validatePassword(password) {
  // Type this comment, then pause 1-2 seconds:
  // Check minimum length of 12 characters, at least one uppercase,
  // one number, one special character
  
  // Duo should suggest the implementation — accept with Tab
}
```

**What to notice:**
- Suggestions appear inline (greyed out text) — accept with `Tab`, reject with `Esc`
- Suggestions are context-aware: if you've defined types elsewhere in the file, Duo uses them
- Suggestions respect the existing code style in the file

**Prediction question:** Code Suggestions is sending snippets of your code to a remote model. For an on-premise GitLab instance processing classified government code, is Code Suggestions available? What would you need?

*Answer: GitLab Duo is available on Self-Managed (SM) instances. Data residency and air-gapped configurations require Self-Hosted Models (GitLab 17+) where the model runs inside your infrastructure.*

---

### Lab 3.1c — Duo Chat

Duo Chat is a **conversational AI** with context about your GitLab work items.

**Access:** Any GitLab page → bottom-right **Duo Chat** icon (or `/` in VS Code)

**Exercises to run in the lab:**

```
# In a Merge Request:
"Summarize the changes in this MR"
"What are the potential security concerns with these changes?"
"Write a commit message for these changes"

# In a pipeline failure:
"Why did this pipeline job fail? What should I check?"
[paste the job log if Duo doesn't have context]

# In a vulnerability finding:
"Explain CVE-2021-44228 in the context of my Java application"
"How do I remediate this SQL injection vulnerability?"

# In an issue:
"Break this issue into subtasks with effort estimates"
"What questions should I ask before implementing this feature?"
```

**Important: Duo is a tool, not an oracle.** Always review generated code before committing. Duo can hallucinate API names, suggest deprecated patterns, or miss your project's conventions. Trust, but verify.

---

### Lab 3.1d — Vulnerability Explanation & Remediation

This is one of the highest-value Duo features for security-conscious teams.

1. Navigate to **Secure → Vulnerability Report**
2. Open a finding (e.g., a SAST finding for SQL injection)
3. Click **"Explain with AI"** → Duo explains the vulnerability in plain English
4. Click **"Generate remediation"** → Duo suggests a code fix

**Try remediating the vulnerable code:**
```javascript
// Vulnerable code (Duo will find this via SAST):
const query = "SELECT * FROM users WHERE id = " + userId;
db.query(query);

// After Duo remediation suggestion:
const query = "SELECT * FROM users WHERE id = ?";
db.query(query, [userId]);
```

---

## Section 3.2 — Value Stream Analytics & DORA Metrics

### The DORA Framework

DORA (DevOps Research and Assessment) identified **four key metrics** that predict software delivery performance and organizational outcomes:

| Metric | What it measures | Elite performers |
|---|---|---|
| **Deployment Frequency** | How often you deploy to production | Multiple times per day |
| **Lead Time for Changes** | Time from commit to production | < 1 hour |
| **Change Failure Rate** | % of deployments causing incidents | 0–5% |
| **Time to Restore** | How long to recover from an incident | < 1 hour |

These are **lagging indicators**. They tell you where you are. Value Stream Analytics tells you **why** you are there.

### Mechanism: How GitLab Calculates DORA

GitLab derives DORA metrics from **events already happening** in your workflow:

```
Deployment Frequency:
  Count of successful pipeline runs on production environment
  (per day, week, month)

Lead Time for Changes:
  first_commit_timestamp → production_deployment_timestamp
  Median across all commits in the period

Change Failure Rate:
  (deployments that triggered an incident) / (total deployments)
  Incidents detected via: Issue labeled "incident" or PagerDuty integration

Time to Restore:
  incident_created_timestamp → incident_resolved_timestamp
  Derived from Incident issues
```

**No instrumentation required.** GitLab uses existing CI/CD and Issue data.

### Lab 3.2 — Configure a Production Environment for DORA

DORA metrics only activate when you have a **named production environment**.

```yaml
# .gitlab-ci.yml

deploy-production:
  stage: deploy
  script:
    - echo "Deploying to production..."
    - ./deploy.sh
  environment:
    name: production        # This name triggers DORA tracking
    url: https://myapp.com
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
```

After triggering this job:
1. Project → **Analyze** → **CI/CD Analytics** → **DORA Metrics** tab
2. Select time range: **Last 30 days**
3. You should see Deployment Frequency populated

**Group-level DORA:**
Group → **Analyze** → **CI/CD Analytics**  
This aggregates DORA metrics across all projects in the group.

---

## Section 3.3 — Productivity Analytics

### What it is

Productivity Analytics gives **per-developer and per-team** insights into contribution patterns. Unlike DORA (which measures process health), Productivity Analytics measures **individual and team throughput**.

### Available Metrics

- **MR throughput**: MRs merged per developer per week
- **Code review time**: time from MR opened to first reviewer comment
- **Code review depth**: comment count, review iterations
- **Commit frequency**: commits per day per developer
- **Issue closure rate**: issues closed per developer per week

### Lab 3.3 — Explore Productivity Analytics

Group → **Analyze** → **Productivity Analytics**

1. Set date range to **Last 90 days**
2. Filter by **Label: team::platform**
3. Observe **MR throughput** chart: is it trending up or down?
4. Click into a developer's name → see their individual MR history

**The ethical use conversation (trainer-led):**

> Productivity Analytics is a tool for **team health discussions**, not performance reviews. A developer with low MR throughput might be working on a complex, high-value task. A developer with high MR throughput might be shipping small fixes. Context matters. Never use this data in isolation for performance evaluation.

**Trade-off:** Measuring what is measurable is not the same as measuring what matters. MR count is a proxy for productivity, not a measure of it.

---

## Section 3.4 — Free Guest User Model

### What it is

GitLab Ultimate allows **unlimited Guest users at no additional per-seat cost**. Guests can:
- View issues, epics, roadmaps
- Comment on issues
- View code (if project visibility allows)
- View CI/CD pipelines and their status

Guests **cannot:**
- Push code
- Create branches
- Approve MRs
- Create issues (in some configurations)

### When to use this

| Use case | Why Guest access works |
|---|---|
| Executive stakeholders viewing roadmaps | They need visibility, not edit access |
| External auditors reviewing compliance evidence | Read-only access to pipelines and issues |
| Business analysts tracking feature progress | Issue view without code access |
| Third-party security reviewers | Vulnerability report view without code write |
| Customer success teams tracking customer-reported bugs | Issue tracking without touching code |

### Lab 3.4 — Add a Guest User

1. Group → **Members** → **Invite members**
2. Enter email address → Role: **Guest**
3. Expiry date: set to training end date
4. Click **Invite**

The invited user will see: Epics, Issues, Roadmap, CI/CD status.  
The invited user will NOT see: Code editor, Settings, MR diffs (unless project is public).

---

## Trade-offs Summary

| Feature | Value | Risk |
|---|---|---|
| Code Suggestions | 30–40% less boilerplate | Generated code needs review; can introduce subtle bugs |
| Duo Chat in MR | Faster context-building for reviewers | Summaries are generated, not authoritative |
| DORA Metrics | Objective delivery measurement | Gameable: deploy frequency goes up if you split deployments artificially |
| Productivity Analytics | Team health signals | Can create surveillance culture if misused |
| Free Guest Users | Stakeholder visibility at no seat cost | Too many guests can make notification noise unmanageable |

---

## Failure Modes

| Failure | Root cause | Fix |
|---|---|---|
| Code Suggestions not appearing in VS Code | Extension not authorized or token expired | Re-authenticate in GitLab Workflow settings |
| DORA Deployment Frequency shows 0 | No environment named "production" in CI/CD | Add `environment: name: production` to deploy job |
| Duo Chat says "I don't have context about this" | Feature used outside a GitLab page (e.g., standalone chat) | Use Duo Chat within a specific MR, Issue, or Pipeline page for context |
| Productivity Analytics shows no data | Group has no merged MRs in the selected period | Extend date range; verify group-level permissions |

---

## Exit Check — Answer Without Notes

1. **(L2)** How does GitLab calculate Lead Time for Changes? Name the two timestamps it uses. What GitLab entity must exist for this measurement to work?
2. **(L3)** Your DORA metrics show Deployment Frequency = 1/week and Lead Time = 3 days. Your VSA shows the "Review to Merge" stage takes 2.5 days on average. What is the one intervention most likely to improve both DORA metrics simultaneously?
3. **(L4)** Your CTO wants to use Productivity Analytics to identify underperforming developers. You believe this is the wrong use of the tool. Make the case against it using the data model — what does the metric actually measure, and where does it break down as a performance proxy?
