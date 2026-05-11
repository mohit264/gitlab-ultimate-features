# Solution — Module 02: Portfolio Management & Planning

## What This Solution Contains

| File | Purpose |
|---|---|
| `setup-epics.sh` | GitLab API script to create the full Epic/Issue hierarchy programmatically |
| `compliance-framework.yml` | Compliance pipeline that enforces SAST on all projects in a group |

---

## Why Use an API Script Instead of the UI?

The lab asks you to build the Epic hierarchy manually through the UI. The script here is the **solution key** — it shows you the exact data model that underlies what the UI does. Understanding the API helps when:

- You need to seed Epic structures across multiple groups at once
- You're building a Jira-to-GitLab migration
- You want to test Epic roll-up logic programmatically

The UI and the API create identical objects.

---

## Reasoning Behind the Hierarchy Design

```
Platform Reliability Initiative (Group-level Epic)
├── Observability Stack (Child Epic)
│   ├── Deploy Prometheus (Issue, weight: 3)
│   ├── Configure Grafana dashboards (Issue, weight: 2)
│   └── Set up alerting rules (Issue, weight: 2)
├── Incident Response (Child Epic)
│   ├── Define on-call rotation (Issue, weight: 1)
│   └── Create runbooks for top 5 alerts (Issue, weight: 3)
└── Capacity Planning (Child Epic)
    ├── Audit current resource usage (Issue, weight: 2)
    └── Define auto-scaling policies (Issue, weight: 3)
```

**Why 3 levels (Initiative → Workstream → Task)?**

- **Initiative**: Owned by VP/Director. Represents a business outcome ("99.9% SLA"). Not decomposed further at this level.
- **Workstream (Child Epic)**: Owned by a tech lead. Represents a coherent area of work a team can own. Maps to a Roadmap bar.
- **Task (Issue)**: Owned by an individual engineer. Has a weight (story points), due date, and closes via MR.

More than 3 levels adds bureaucracy without clarity. The 5-level Epic nesting limit exists, but you rarely need more than 3 levels in practice.

**Why are Issues linked to Child Epics, not the parent Epic?**

Child Epics roll up their issue counts to the parent automatically. If you link issues directly to the parent Epic (skipping the child Epic level), you lose the ability to see workstream-level progress. The parent's progress bar reflects the aggregate across all children — this only works correctly when the hierarchy is maintained.

---

## Roadmap Dates: What Goes Wrong

The most common mistake: creating Epics with no start/due date and wondering why the Roadmap is empty.

**Rule:** Every Epic must have both a start date AND a due date to appear on the Roadmap.

| Field | What happens if missing |
|---|---|
| Start date | Epic not shown on Roadmap |
| Due date | Epic shown as starting but never ending (no right edge on bar) |
| Both missing | Epic invisible on Roadmap |

**Tip for the lab:** Set the parent Epic dates to encompass the quarter. Set child Epic dates to the realistic sub-periods. GitLab does not enforce that child dates fall within parent dates — but visually it looks wrong if they don't.

---

## Value Stream Analytics — What Data You Need Before It's Useful

VSA requires **process events to exist in the data**:

| Stage | What must exist in GitLab |
|---|---|
| Issue created | Any issue |
| Issue assigned | Someone must click "Assign" |
| In progress | Label `status::in-progress` must be applied |
| Code review | An MR must be opened |
| Merged | The MR must be merged |
| Deployed | A pipeline must run against a named environment |

If any of these are skipped (e.g., devs never set the `in-progress` label), that stage shows 0 items and inflated time in adjacent stages. VSA reveals **process gaps** before it reveals process performance.

---

## Requirements (GitLab 16+ Note)

The lab instructions reference `Project → Plan → Requirements`. As of GitLab 16.x, the Requirements feature is being deprecated in favor of **Work Items** (a unified task model). If you don't see the Requirements section:

1. Check `Project → Settings → General → Visibility, project features → Requirements` — it may be disabled
2. On newer GitLab versions, use Issues with the "Requirement" issue type instead
3. The JUnit XML artifact integration (`artifacts.reports.junit`) still works the same way regardless of which UI you use

---

## Common Mistakes

| Mistake | Symptom | Fix |
|---|---|---|
| Creating Epics in a Project instead of the Group | Epic doesn't appear in Group Roadmap | Navigate to Group → Plan → Epics, not Project → Issues |
| No dates on Epics | Roadmap is empty | Add start + due date to every Epic |
| Issues linked to wrong level of Epic hierarchy | Progress bars inaccurate | Re-assign Issue to the correct Child Epic |
| VSA shows 0 in all stages | No historical events or wrong group selected | Extend date range; ensure issues exist in the selected group |
