# Module 02 — Portfolio Management & Planning

> **Duration:** 75 minutes  
> **Pillars covered:** Multi-level Epics · Portfolio Roadmaps · Requirements Management · Value Stream Management

---

## The Pain (Start Here)

An engineering organization has 12 teams, 4 product lines, and 3 quarters of roadmap to deliver. The VP of Engineering asks: "What is the current status of the Customer Portal initiative?"

The answer requires:
- Checking Jira for some teams
- Reading a Confluence page for others
- Asking a Slack channel
- Aggregating a spreadsheet

It takes 2 days. The answer is already stale.

### Root Cause

Planning was **fragmented across tools** with no single model connecting strategy (objectives) → portfolio (themes) → product (features) → execution (tasks). Every level of abstraction lived in a different system, owned by a different team, with no automated roll-up.

---

## The Mechanism: GitLab's Planning Hierarchy

GitLab provides a **nested hierarchy** where every level of work is traceable to the level above it:

```
Organization
    │
    ▼
Group (e.g., "Platform Engineering")
    │
    ▼
Epic (e.g., "Q3 Customer Portal Revamp")
    │
    ├── Child Epic (e.g., "Authentication Overhaul")
    │       ├── Child Epic (e.g., "SSO Integration")
    │       │       └── Issues (tasks, bugs, features)
    │       └── Issues
    │
    └── Child Epic (e.g., "Performance Improvements")
            └── Issues
```

This is not just a UI hierarchy — it is a **data model**. Every issue rolled up to an Epic. Every Epic's health, progress, and due date calculated from its children. One query, complete visibility.

---

## Section 2.1 — Multi-level Epics

### What is an Epic?

An Epic is a **long-lived, high-level body of work** that spans multiple issues and potentially multiple milestones. In GitLab Ultimate, Epics can be:
- Nested up to **5 levels deep**
- Assigned to a **group** (not a project — this is key)
- Given a **start date** and **due date**
- Given a **health status** (On track / Needs attention / At risk)

### Epic vs Issue — The Distinction

| | Epic | Issue |
|---|---|---|
| Lives in | Group | Project |
| Represents | A strategic body of work | A unit of executable work |
| Closed by | Closing all child issues/epics | A commit, MR, or manual close |
| Time horizon | Weeks–Months | Hours–Days |

### Lab 2.1 — Build a Multi-level Epic Hierarchy

**Scenario:** You are planning a "Platform Reliability" initiative. Build the hierarchy below.

```
Epic: Platform Reliability Initiative (Q3)
├── Child Epic: Observability Stack
│   ├── Issue: Deploy Prometheus
│   ├── Issue: Configure Grafana dashboards
│   └── Issue: Set up alerting rules
├── Child Epic: Incident Response
│   ├── Issue: Define on-call rotation
│   └── Issue: Create runbooks for top 5 alerts
└── Child Epic: Capacity Planning
    ├── Issue: Audit current resource usage
    └── Issue: Define auto-scaling policies
```

**Step-by-step:**

```bash
# Step 1: Navigate to your Group (not a project)
# Group → Plan → Epics → New Epic

# Create parent Epic:
Title: "Platform Reliability Initiative"
Start date: First day of current quarter
Due date: Last day of current quarter
Description: |
  Improve platform reliability from 99.5% to 99.9% SLA.
  Three workstreams: Observability, Incident Response, Capacity.
```

```bash
# Step 2: Create child Epics
# Open "Platform Reliability Initiative" → Child Epics → Add
# Create "Observability Stack"
# Create "Incident Response"
# Create "Capacity Planning"
```

```bash
# Step 3: Create Issues and link to child Epics
# Navigate to your Project → Issues → New Issue
# Title: "Deploy Prometheus"
# In the right panel: Epic → select "Observability Stack"
# Assign to yourself, set weight: 3
```

**Repeat** for all issues in the hierarchy above.

**Verify:** Group → Plan → Epics → Open "Platform Reliability Initiative"  
You should see:
- Progress bar showing % of issues completed
- Child Epic progress bars
- Total issue count and completed count

---

## Section 2.2 — Portfolio Roadmaps

### What is a Roadmap?

A Roadmap is a **timeline visualization** of Epics across a group. It answers: "When are these bodies of work happening, relative to each other and to the calendar?"

### How it works internally

GitLab renders Roadmaps from the **start date** and **due date** fields on Epics. No separate configuration. No Gantt tool. The data you entered on the Epic is the Roadmap.

```
Epic data model:
  { title, start_date, due_date, status, child_epics[], issues[] }
        │
        ▼
  Roadmap renderer: maps dates to pixels on a timeline
        │
        ▼
  Groups Epics by level, renders bars, connects parent-child
```

### Lab 2.2 — Configure and Read a Portfolio Roadmap

1. Group → **Plan** → **Roadmap**
2. Observe your Epic hierarchy as a timeline
3. Use the zoom controls: **Week / Month / Quarter**
4. **Set health status** on one Epic:
   - Open "Observability Stack" → Edit → Health status: **Needs attention**
   - Return to Roadmap — the bar changes color (yellow)

**Filtering the roadmap:**
```
Group → Plan → Roadmap
  Filter by: Label = "Q3"
  Filter by: Milestone = "Q3 2025"
  Filter by: Author = yourself
```

**Useful practice:** Add a label `team::platform` to your Epics and issues. Now the roadmap can be filtered to show only Platform team work. This is how large organizations use one GitLab instance for multiple teams without roadmap clutter.

### Milestone vs Epic — Don't Confuse These

| | Milestone | Epic |
|---|---|---|
| Purpose | Time-bound container (sprint, release) | Work-based container (feature, initiative) |
| Lives in | Project or Group | Group |
| Contains | Issues | Issues and child Epics |
| Shown on | Burndown chart | Roadmap |

---

## Section 2.3 — Requirements Management

### The Pain
Regulated industries (medical devices, aerospace, financial software) need to demonstrate that every requirement was implemented and tested. Without traceability, this is done in spreadsheets — disconnected from actual code.

### Mechanism: Requirements → Test Cases → Issues

GitLab Requirements live in: **Project → Plan → Requirements**

```
Requirement (e.g., "REQ-001: System shall encrypt all PII at rest")
      │
      └── Satisfied by: Issue #47 "Implement AES-256 field encryption"
              │
              └── Tested by: Test Case "TC-001: Verify PII fields encrypted"
                      │
                      └── Run in: Pipeline job (test results injected via JUnit XML)
```

### Lab 2.3 — Create Requirements with Traceability

**Step 1: Enable Requirements feature**
Project → **Settings** → **General** → **Visibility, project features** → Enable **Requirements**

**Step 2: Create a Requirement**
Project → **Plan** → **Requirements** → **New requirement**
```
Title: The application shall reject passwords shorter than 12 characters
Description: |
  Security baseline requirement.
  Reference: OWASP ASVS 2.1.1
  Acceptance criteria: All password validation endpoints return 400 for < 12 chars
```

**Step 3: Link to an Issue**
- Open an existing Issue
- Right panel → **Requirement** → Select your requirement

**Step 4: Inject test results**
```yaml
# .gitlab-ci.yml — publish JUnit test results

test:
  stage: test
  script:
    - npm test -- --reporter junit --output junit.xml
  artifacts:
    reports:
      junit: junit.xml   # GitLab reads this and links to Requirements
```

After the pipeline runs, return to the Requirement — it now shows **Satisfied** with the linked test run.

---

## Section 2.4 — Value Stream Management

### The Pain
Engineering delivers 40 story points per sprint. Leadership says velocity is too slow. But nobody knows where time is actually being lost — is it in code review? Waiting for deployment approvals? Blocked by dependencies?

### The Core Concept: Value Stream

A **Value Stream** is the end-to-end flow of work from "idea" to "running in production". Value Stream Management measures **how long work spends at each stage**.

### GitLab's Value Stream Stages (default)

```
Issue created → Issue assigned → Issue in progress → 
Code review → Merge → Staging deploy → Production deploy
      ↑               ↑                  ↑               ↑
   Plan time    Review time         Staging time    Deploy time
```

Each stage has a **median cycle time**. The longest stage is your **primary bottleneck**.

### Lab 2.4 — Configure a Custom Value Stream

Group → **Analyze** → **Value stream analytics** → **Create new value stream**

**Add custom stages:**

| Stage Name | Start Event | End Event |
|---|---|---|
| Idea to Design | Issue created | First comment by design |
| Design to Dev | Issue labeled `status::in-progress` | First commit pushed |
| Dev to Review | First commit pushed | MR approved |
| Review to Deploy | MR approved | Pipeline succeed on main |
| Deploy to Close | Pipeline succeed | Issue closed |

```bash
# In GitLab UI:
# Group → Analyze → Value Stream Analytics
# "Create new value stream" → Name: "Platform Engineering VSA"
# Add stages using the dropdowns above
# Save → data begins populating from historical events
```

**Reading the VSA output:**
- **Median time** per stage: the 50th percentile of all items that passed through
- **Total time**: sum of all stage medians = theoretical lead time
- **Items in stage**: current WIP count (high count = bottleneck)

### Trade-off

Value Stream data is **only as good as your process hygiene**. If developers don't label issues, skip the `in-progress` state, or bypass the staging environment, the data has gaps. VSA reveals process gaps — but it cannot fix them.

---

## Trade-offs Summary

| Feature | When to use | When it adds overhead |
|---|---|---|
| Multi-level Epics | 3+ teams, 3+ month initiatives | Solo teams, 2-week sprints |
| Portfolio Roadmaps | Executive visibility, cross-team coordination | Single-team projects |
| Requirements | Regulated industries, formal traceability | Startups, fast iteration |
| Value Stream Analytics | Finding bottlenecks, measuring delivery improvement | When process is too immature to measure |

---

## Failure Modes

| Failure | Root cause | Fix |
|---|---|---|
| Roadmap shows no Epics | Epics have no start/due date set | All Epics must have explicit dates |
| VSA shows 0 items in all stages | Feature flag not enabled or group has no issues yet | Enable Analytics feature in Group settings |
| Child Epics not appearing under parent | Created in wrong group (project-level vs group-level) | Epics must be created at Group level |
| Requirements show "unsatisfied" after test run | JUnit XML format incorrect or artifact path wrong | Validate with `cat junit.xml` in CI job |

---

## Exit Check — Answer Without Notes

1. **(L2)** Where does a GitLab Roadmap get its timeline data from? What happens if a due date is not set on an Epic?
2. **(L3)** Your Value Stream Analytics shows that the "Dev to Review" stage has a median of 4 days. Your CEO wants to cut this to 1 day. Name two process changes you'd investigate first, and what VSA data would tell you which one to address.
3. **(L4)** A regulatory auditor asks: "Show me evidence that Requirement REQ-001 was tested before the last production deployment." Walk through the GitLab interface path that produces that evidence.
