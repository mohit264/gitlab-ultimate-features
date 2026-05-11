# Solution — Module 03: Enterprise DevOps & Analytics

## What This Solution Contains

| File | Purpose |
|---|---|
| `.gitlab-ci.yml` | Pipeline with DORA-enabled production environment and Duo-friendly artifacts |

---

## The One Thing That Unlocks DORA: the Environment Name

DORA metrics in GitLab are derived from deployment events. A deployment event only records if the pipeline job has an `environment:` block. And the Deployment Frequency metric only counts deployments to **production** — GitLab looks for an environment named exactly `production` (case-sensitive).

```yaml
# This triggers DORA tracking:
environment:
  name: production     # Must be exactly this string

# This does NOT trigger DORA tracking:
environment:
  name: prod           # Close but not recognized
  name: Production     # Wrong case
  name: live           # Different name entirely
```

This is the most common DORA setup mistake in the lab. The fix is always: check the exact environment name.

---

## How GitLab Calculates Each DORA Metric

### Deployment Frequency

```
Count of successful pipeline runs that have a job with environment: name: production
Grouped by: day / week / month (depending on your view selection)
```

Pitfall: if you manually retrigger a failed deploy, that counts as one more deployment. This can inflate the metric — but it's also accurate, since you really did deploy again.

### Lead Time for Changes

```
For each commit merged to main:
  lead_time = production_deployment_timestamp - first_commit_timestamp

GitLab reports the MEDIAN lead time across all commits in the period.
```

Note: "first commit timestamp" is when the commit was authored, not when the MR was opened. If a developer commits locally for 2 days before pushing, those 2 days count as lead time — this is intentional and accurate.

### Change Failure Rate

```
(deployments that triggered an incident) / (total deployments in period)

"Triggered an incident" means: an Issue labeled "incident" was created within
the same window as the deployment, AND the Issue was linked to the deployment.
```

To make this work: use GitLab's built-in Incident management (`Project → Monitor → Incidents`) and let the post-deployment incident issue be created automatically via alerting.

### Time to Restore

```
incident_created_timestamp → incident_resolved_timestamp
Measured on Issues with type "Incident"
```

This requires using GitLab's native Incident issues — it doesn't pick up issues labeled `bug` or `outage`.

---

## Why Code Suggestions Work Better With Good Commit Messages and Doc Comments

Duo Code Suggestions uses:
- The current file content
- Recent changes in the same file
- Function signatures and type information in scope

It does NOT use:
- Other files in the project (unless they're imported in scope)
- Pipeline logs
- Issue descriptions

Implication: well-typed code (TypeScript over JavaScript, type hints in Python) gives Duo much more context and produces higher-quality suggestions. In the lab, adding JSDoc comments to the function you're about to implement gives Duo the description it needs to generate the right implementation.

---

## The Ethical Use of Productivity Analytics

The lab includes a trainer-led discussion. Here's the deeper reasoning:

**What the metric measures:** MR throughput (MRs merged per developer per week) counts discrete units of merge activity.

**Where it breaks down as a performance proxy:**

1. **Task size normalization**: A developer merging 1 MR that rewrites the auth system is doing more value-creating work than a developer merging 5 MRs that each update a README. The metric counts both the same.

2. **Blocking vs. contributing**: A developer who unblocks 3 other developers through code review, architecture decisions, and pair programming produces enormous value — none of which appears in their own MR count.

3. **Context switching penalty**: A developer working across 5 projects in the same week may have fewer MRs than one working on a single focused task, because context switching has a real productivity cost. Penalizing them for context switching is counterproductive.

4. **Measurement incentives**: If developers know they're being evaluated on MR count, they'll split work into smaller MRs. The metric goes up; the codebase gets noisier. This is Goodhart's Law in action.

**The correct use**: Look for team-level trends over time, and use it as a conversation starter ("I notice MR throughput dropped in November — was that a particularly complex feature?"), not as a performance score.

---

## DORA Tier Benchmarks (For Context)

| Metric | Elite | High | Medium | Low |
|---|---|---|---|---|
| Deployment Frequency | Multiple/day | Weekly | Monthly | 6+ months |
| Lead Time | < 1 hour | 1 day – 1 week | 1 week – 1 month | > 6 months |
| Change Failure Rate | 0–5% | 5–10% | 10–15% | > 15% |
| Time to Restore | < 1 hour | < 1 day | 1 day – 1 week | > 1 week |

Elite performers are not 2x better than medium performers — they're orders of magnitude different. This is because the metrics are interconnected: higher deployment frequency → smaller changes → lower failure rate → faster restore time.

---

## Common Mistakes

| Mistake | Symptom | Fix |
|---|---|---|
| Environment named `prod` not `production` | DORA shows 0 deployments | Rename environment in `.gitlab-ci.yml` |
| Duo Chat says "I don't have context" | Generic responses, not project-aware | Use Duo Chat from within a specific GitLab page (MR, Issue, Pipeline), not from the standalone chat URL |
| Code Suggestions not appearing in VS Code | No inline completions | Re-authenticate: GitLab Workflow extension → Settings → Sign in again |
| DORA Lead Time shows unreasonably high values | Old commits included, or dates wrong | Confirm pipeline has run against `main` recently; check commit timestamps |
