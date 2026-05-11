# Trainer Notes — Module 02: Portfolio Management & Planning

> **Duration:** 75 minutes  
> **Pre-session action:** Create the complete Epic hierarchy in your demo Group before this session so you can show the final state.  
> **Goal:** Every student has a multi-level Epic hierarchy visible on the Group Roadmap with health status indicators.

---

## Pre-Session Setup (During Lunch Break)

In your **trainer's demo group** (not a student's project), pre-create the full Epic hierarchy from Lab 2.1 so you can show the completed state when explaining the mechanism.

1. Create parent Epic: "Platform Reliability Initiative" — set start/due dates to the current quarter
2. Create three child Epics: "Observability Stack", "Incident Response", "Capacity Planning"
3. Set start/due dates on all child Epics (within the parent's date range)
4. Create 7 issues and link them to the appropriate child Epics
5. Set health status on one Epic to "Needs attention" to demo the color change on the Roadmap
6. Navigate to Group → Plan → Roadmap — confirm you see all three bars

> **Why pre-create it?** Students' Roadmaps will be empty at the start of Lab 2.2 while they're building the hierarchy. Your demo shows what they're building toward.

---

## Critical Concept: Group vs. Project (Say This Before Any Lab)

This distinction trips every first-time GitLab user. Say it clearly before the first lab:

*"GitLab has two levels: Groups and Projects. Think of a Group as a department or team folder. A Project is one repository inside that folder.*

*Epics live at the Group level. Issues live at the Project level. Roadmaps are at the Group level. Value Stream Analytics is at the Group level.*

*If you ever can't find something and the README says 'Group → Plan → Epics', make sure you're navigating to the Group, not the Project. The URL looks like:*
- *Group: `gitlab.com/<group-name>`*
- *Project: `gitlab.com/<group-name>/gitlab-ultimate-lab`*

*See the difference? The project URL has your project name after the group name."*

---

## Teaching the Pain Scenario (5 min)

Ask: *"How does your team currently answer 'what's the status of the Customer Portal initiative?' How many tools do you open?"*

Collect answers (Jira, Confluence, Slack, email, spreadsheets). Write them on the board. Then:

*"Every one of those is a separate data model. The Jira ticket knows nothing about the Confluence doc. The Slack message has no link to the actual work. You spend two days aggregating. GitLab's answer: one data model. Epics contain Issues. Issues link to MRs. MRs trigger pipelines. Pipelines update DORA metrics. The VP's question is one click."*

---

## Lab Navigation: Exact UI Paths

| What they're looking for | Exact path |
|---|---|
| Create an Epic | **Group** (not project) → left sidebar → **Plan** → **Epics** → **New epic** button |
| Create a Child Epic | Open parent Epic → **Child epics** tab → **Add** → **Create new epic** |
| Link an Issue to an Epic | Open the Issue → right sidebar → **Epic** → select from dropdown |
| View the Roadmap | **Group** → left sidebar → **Plan** → **Roadmap** |
| Set Epic health status | Open the Epic → **Health status** dropdown (right sidebar) |
| Milestone vs Epic navigation | Milestones: **Project → Plan → Milestones** / Epics: **Group → Plan → Epics** |
| Value Stream Analytics | **Group** → left sidebar → **Analyze** → **Value stream analytics** |
| Enable Requirements | **Project → Settings → General → Visibility, project features** → toggle **Requirements** |

---

## Lab 2.1 — Multi-level Epic Hierarchy

### Step 1: Creating the Parent Epic

Navigate live on screen while students follow:

1. Go to **your Group** (click group name in the breadcrumb at top of page)
2. Left sidebar → **Plan** → **Epics**
3. Click **New epic** (blue button, top right)
4. Fill in:
   - **Title:** Platform Reliability Initiative
   - **Start date:** First day of the current quarter (fixed) — enter manually, e.g., `2025-07-01`
   - **Due date:** Last day of the current quarter (fixed) — e.g., `2025-09-30`
   - **Description:** (copy from README)
5. Click **Create epic**

**What students should see:** The Epic now appears in the Epics list. Click it — there's a progress bar at 0% (no issues yet) and an empty "Child epics" section.

### Step 2: Creating Child Epics

1. While viewing the parent Epic, click the **Child epics** tab
2. Click **Add** → **Create new epic** (not "Add existing epic" — we're creating new ones)
3. Create "Observability Stack" with dates within the parent's range
4. Repeat for "Incident Response" and "Capacity Planning"

**Common mistake students make:** They navigate away from the parent Epic and create Child Epics from the Group Epics list — those are created as top-level Epics, not children. They need to create them FROM the parent Epic's Child epics tab.

**Fix if this happens:** Open the incorrectly-created Epic → right sidebar → **Parent** → select the correct parent Epic.

### Step 3: Creating Issues and Linking Them

1. Navigate to your **Project** (not Group)
2. Left sidebar → **Plan** → **Issues** → **New issue**
3. Title: "Deploy Prometheus"
4. In the right sidebar → **Epic** → select "Observability Stack"
5. **Weight:** 3 (assign weights so the progress calculation is meaningful)
6. Click **Create issue**

**What to observe:** Go back to Group → Plan → Epics → open the parent Epic. You should see the progress bar now shows a fraction (e.g., "1/7 issues") and the Observability Stack child shows "1 issue".

### Verification of Correct Setup

After all issues are created, students should see in the parent Epic:
- A progress bar showing `X / 7 issues`
- Three child Epics, each with their own progress bars
- Total issue count matching the hierarchy

If progress bar shows 0 issues: the issues weren't linked to Epics correctly. Have them open one issue, check the Epic field in the right sidebar.

---

## Lab 2.2 — Portfolio Roadmaps

### Prerequisites Before Opening Roadmap

Every Epic MUST have both a start date AND a due date. If either is missing, the Epic will not appear on the Roadmap. **Check this before sending students to the Roadmap view.**

Say: *"Before you navigate to the Roadmap — open each Epic you created and verify it has both a start date AND a due date. If either is missing, the bar won't appear. This is the most common reason Roadmaps look empty."*

### Reading the Roadmap

Navigate to Group → Plan → Roadmap. Walk through what students see:

*"Each horizontal bar represents one Epic. The left edge is the start date, the right edge is the due date. The color indicates health status: green = On track, yellow = Needs attention, red = At risk, grey = no status set.*

*The hierarchy is shown with indentation: the parent bar is wider, child Epics appear below it slightly indented.*

*Zoom controls: switch between Week, Month, Quarter. For a 3-month initiative, Quarter view usually makes the most sense.*

*Filters: you can filter by milestone, label, author. If a large organization has 50 Epics, the filter by label (e.g., `team::platform`) keeps the Roadmap readable."*

**Demo health status change:**
1. Open one child Epic → set health status to "Needs attention"
2. Return to Roadmap (don't refresh — it updates in real-time for health status changes)
3. The bar for that Epic should turn yellow

---

## Lab 2.3 — Requirements Management

### GitLab 16+ Important Note

The Requirements feature (Project → Plan → Requirements) was deprecated in GitLab 16.x in favor of Work Items. What this means for the lab:

**If students see the Requirements section:** They're on GitLab ≤ 16.3 or the feature hasn't been removed yet — follow the lab as written.

**If students don't see Requirements in Plan:**
1. Try enabling it: **Project → Settings → General → Visibility, project features → Requirements** → toggle ON
2. If still not there: their GitLab version has fully migrated. Use Issues with the "Requirement" issue type instead:
   - Project → Plan → Issues → New issue
   - Issue type: **Requirement** (select from dropdown at top)
   - Fill in the same fields

The JUnit artifact connection (`artifacts.reports.junit`) works identically regardless of which UI you use.

### What "Satisfied" Means

When a test run publishes a JUnit XML file, GitLab reads the test names. If a test name matches a requirement title or ID (like "REQ-001"), it marks the requirement as "Satisfied."

For the lab, the requirement title is: *"The application shall reject passwords shorter than 12 characters"*

The test name in `tests/app.test.js` would need to match this for auto-satisfaction. For training purposes, showing the manual "Mark as Satisfied" button is sufficient.

---

## Lab 2.4 — Value Stream Analytics

### Why VSA Might Show Empty Data

VSA uses **historical events**. If students just created their project, there's almost no history. Tell them:

*"VSA needs events to have happened: issues created, assigned, labeled 'in-progress', MRs opened, merged, and deployed. Since we just set up the project today, most stages will show 0 items. The data accumulates over weeks. In your production environment, you'll have months of history and VSA will show real bottlenecks."*

**For the training demo:** Use your trainer demo project that has more activity, or explain the concepts using the stage configuration UI even if data is empty.

### Creating the Custom Value Stream

1. Group → **Analyze** → **Value stream analytics**
2. If this page is empty or says "No value streams," click **Create new value stream**
3. Name it: "Platform Engineering VSA"
4. Add stages using the dropdowns (exactly as shown in the README table)
5. Click **Create value stream**

**What students should see:** A list of stages with median time (likely 0 or "-" for a new project) and an item count.

### Reading the Stage Data

Once you have data (use trainer demo project if available):
- **Median time:** The 50th percentile. Half of items through this stage took less time, half took more.
- **Items in stage:** Current work in progress. A high number means work is piling up here — it's the bottleneck.
- **Total:** Sum of all stage medians ≈ your theoretical end-to-end lead time

*"If one stage has 40 items and all others have 2–3, that's your bottleneck. VSA doesn't tell you WHY it's a bottleneck — that requires process investigation. But it tells you WHERE to look."*

---

## The Ethical Use Discussion (Value Stream Data)

If a student asks "Can we use VSA to fire slow developers?" — this is a good teachable moment:

*"VSA measures stage time, not individual performance. If the 'Dev to Review' stage takes 4 days, it might mean: reviewers don't have enough time, the team has 3 open incidents consuming review capacity, the MRs are too large to review quickly, or the codebase has no test coverage so reviewers spend extra time manually testing. The data tells you the stage is slow — it doesn't tell you who or why. Use VSA to find bottlenecks, then investigate the bottleneck with the team to find root causes."*

---

## Answer Keys — Exit Check Questions

### Question 1 (Level 2)
*"Where does a GitLab Roadmap get its timeline data from? What happens if a due date is not set?"*

**Answer:** The Roadmap gets its data from the `start_date` and `due_date` fields set manually on each Epic. These are not calculated from child Issues — they're set explicitly by whoever creates or manages the Epic. If a due date is not set, the Epic is **completely invisible on the Roadmap**. GitLab doesn't render an "open-ended" bar — it omits the Epic entirely. This is the most common reason a Roadmap appears empty when Epics definitely exist.

---

### Question 2 (Level 3)
*"'Dev to Review' stage median = 4 days. CEO wants 1 day. Two process changes to investigate?"*

**Answer:**

**Process change 1 — Review response time SLA:** If developers submit MRs and wait 2–3 days for a first review comment, the bottleneck is reviewer availability or prioritization. Investigate: look at the time between "MR opened" and "first review comment" in individual MRs. If it's consistently >1 day, implement an SLA: "first review comment within 2 business hours." VSA data that supports this: high item count in the "Dev to Review" stage (work is piling up) with few items moving through.

**Process change 2 — MR size reduction:** Large MRs (500+ line changes) take much longer to review than small ones. Developers working on large features often batch all changes into one MR before asking for review. Investigate: check the average diff size of MRs in the recent period (Project → Merge Requests → look at diffs). If MRs are large, ask teams to split into smaller incremental MRs. VSA data that supports this: consistent 4-day median even with few items in the stage (the time is in the review itself, not the queue).

---

### Question 3 (Level 4)
*"Regulatory auditor asks: 'Show me evidence that REQ-001 was tested before the last production deployment.'"*

**Answer:** The path through GitLab's interface:

1. **Project → Plan → Requirements → REQ-001** — shows the requirement definition (text, status, linked issue)
2. The requirement's status shows "Satisfied" with a linked test run — click the test run link
3. The test run page shows: **which pipeline produced it, the commit SHA, and the timestamp** of when tests ran
4. **Project → Deployments → Environments → production** — click the last production deployment
5. The deployment shows: the **commit SHA, pipeline ID, and timestamp** of the production deploy

**Evidence chain:** Requirement REQ-001 → was satisfied by test run at [timestamp] → in pipeline [ID] → for commit [SHA] → which was deployed to production at [timestamp].

The test run timestamp is BEFORE the production deployment timestamp — this proves the requirement was tested before the deployment went live. Both are stored in GitLab's immutable event log. Print or export this chain for the auditor.

---

## Timing Guide

| Section | Time |
|---|---|
| Pain + Mechanism | 10 min |
| Lab 2.1 (Epic hierarchy) | 20 min |
| Lab 2.2 (Roadmap) | 10 min |
| Lab 2.3 (Requirements) | 10 min |
| Lab 2.4 (VSA) | 15 min |
| Exit Check + discussion | 10 min |
| **Total** | **75 min** |

---

## Common Student Questions

**"Why do I have to set dates on every Epic? Can't it auto-calculate from child issue due dates?"**
> GitLab has a setting to inherit dates from child Epics/Issues, but it's not the default. The default is manual dates because Epics represent business commitments (like a Q3 deadline) that may not match the bottom-up sum of all issue due dates. Enable inherited dates per Epic: Edit Epic → Dates section → change from "Fixed dates" to "Inherited from issues."

**"The Roadmap shows my Epics but they're all on the same line."**
> GitLab shows Epics without a common ancestor as separate rows, not nested. Make sure you've created child Epics FROM the parent Epic (using the Child epics tab), not as standalone Epics that you manually set a parent on afterward. The Roadmap hierarchy only shows when the parent-child relationship is correctly established.

**"I can see Epics in the list but they don't show on the Roadmap."**
> Missing dates. Go back to each Epic, click Edit, and set both start_date and due_date. Roadmap requires both to render the bar.
