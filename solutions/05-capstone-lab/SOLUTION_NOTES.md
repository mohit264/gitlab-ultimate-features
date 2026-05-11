# Solution — Module 05: Capstone Lab

## What This Solution Contains

| File | Purpose |
|---|---|
| `.gitlab-ci.yml` | Complete capstone pipeline answering all Task 1 blanks |
| `CODEOWNERS` | FinSecure ownership rules |
| `compliance/enforce-sast.yml` | Bonus C compliance pipeline |

---

## Task 1 — Answers to the Blanks

### The three security templates (lines with `# Add ... here`)

```yaml
include:
  - template: Security/SAST.gitlab-ci.yml
  - template: Security/Dependency-Scanning.gitlab-ci.yml
  - template: Security/Secret-Detection.gitlab-ci.yml
```

**Why these three and not Container Scanning or DAST?**

The capstone scenario prioritizes the controls that give the most value per minute of pipeline time:

- **SAST** — catches code-level issues (the SQL injection in login.js) in seconds per file
- **Dependency Scanning** — catches the lodash CVE in 1–2 minutes
- **Secret Detection** — catches any accidentally committed credentials in seconds

Container Scanning and DAST are left out because they require a running environment (DAST) or a built image (Container Scanning). For an MR pipeline where you want fast feedback, start with these three. Add Container Scanning to the build stage and DAST to a post-deploy stage as extensions.

---

### The environment name (`name: ???`)

```yaml
environment:
  name: production
```

**Why `production` and not `prod` or `live`?**

GitLab's DORA metrics engine looks for an environment with the exact name `production` (case-sensitive). Any other name creates a deployment record, but won't populate the DORA dashboard. This is the single most important string in the entire DORA setup.

---

### The `when:` value (`when: ???`)

```yaml
rules:
  - if: $CI_COMMIT_BRANCH == "main"
    when: manual
```

**Why `manual` and not `always`?**

The capstone scenario mandates: "All production deployments must be approved by a human." `when: manual` means the deploy job never runs automatically — a human must click the play button. Combined with the Protected Environment approval rule (Task 4), this creates a two-layer gate:

1. `when: manual` — someone must deliberately choose to deploy (not automatic)
2. Protected Environment approval — a different person must approve before the job actually runs

`when: always` would auto-deploy to production on every push to main — correct for CD, but wrong for a regulated fintech environment where the CISO has mandated human approval.

---

## Task 2 — Vulnerability Triage: What Each Status Means

| Status | Meaning | When to use |
|---|---|---|
| Detected | Scanner found it, no human has reviewed it | Initial state — don't leave findings here |
| Confirmed | A human reviewed it and agrees it's a real vulnerability | After you've verified it's not a false positive |
| Resolved | The fix has been deployed and the scanner no longer reports it | After upgrading the vulnerable package |
| Dismissed | Intentionally accepted risk | When the vulnerability is in a non-production code path, or has a compensating control |

**Why always Confirm before creating an issue?**

The Issue created from a vulnerability is linked to the vulnerability record. If the vulnerability is dismissed (false positive) later, the linked issue closes automatically. If you create the issue from an unreviewed finding and it turns out to be a false positive, you have an open issue with no resolution path.

---

## Task 3 — Epic Hierarchy Health Status Logic

The capstone sets:
- Authentication Overhaul: **On track** 
- Dependency Hygiene: **Needs attention**

**Why `Needs attention` for Dependency Hygiene?**

You just found CVEs via Dependency Scanning. The issues haven't been fixed yet. `At risk` would mean the due date is in jeopardy — use that if you're close to the deadline. `Needs attention` signals "there's a problem being actively worked, but we're not yet at risk of missing the deadline."

Health status is a **manual field** — GitLab does not automatically set it based on issue completion percentage. This is intentional: a project can be 90% complete but still `At risk` if the remaining 10% is the hardest part. Health status is a human judgment call.

---

## Task 4 — Protected Environment: The `approver cannot be the deployer` Setting

The capstone scenario is a solo lab, so you'll likely approve your own deployment. In production:

- Enable: "Approver cannot be the deployer" 
- This means the person who clicks "Run pipeline" cannot be the same person who clicks "Approve deployment"
- For the lab, you can temporarily allow self-approval, then re-enable the restriction after demonstrating the flow

---

## Task 5 — DORA Reflection Question Answer

**"What would you need to change to go from 1/week to 5/day without compromising security controls?"**

This is not a technical question — it's a process question. The security controls stay. The deployment frequency improves by:

1. **Smaller changes**: Instead of batching a week's work into one deploy, merge and deploy each individual feature/fix independently. Each MR becomes a deployment candidate.

2. **Feature flags**: Deploy code that isn't live yet. The deployment still counts for DORA, but end-users don't see the feature until the flag is toggled. This decouples "deployment" from "release."

3. **Trusted pipelines**: If SAST, Dependency Scanning, and tests consistently pass, the manual approval becomes a ceremony rather than a safety check. Consider auto-approval for low-risk changes (docs, config) while keeping manual approval for auth/payments code changes.

4. **Shorten the approval cycle**: The Protected Environment notification must reach the approver immediately. Set up Slack notifications for pending approvals: `Project → Settings → Integrations → Slack → Deployment events → Pending approval`.

**The CISO constraint ("all production deployments must be approved") does not conflict with 5/day deployments.** It requires that someone approve — not that approval takes more than 5 minutes. With proper notifications, an approval can happen in 2 minutes.

---

## Bonus C — Compliance Framework: How It Actually Enforces SAST

```yaml
# compliance/enforce-sast.yml
pre-compliance-check:
  stage: .pre    # .pre runs before all other stages, including the project's stages
  image: alpine:latest
  script:
    - grep -q "Security/SAST" "$CI_CONFIG_PATH" || { echo "SAST required"; exit 1; }
```

**Why `stage: .pre`?**

`.pre` is a GitLab built-in stage that runs before any user-defined stages. When this compliance pipeline is injected via a Compliance Framework, the `pre-compliance-check` job runs before any job in the project's own `.gitlab-ci.yml`. If SAST is missing, the pipeline fails immediately — no security scan needed to fail, and the project's jobs never run.

**Why check `$CI_CONFIG_PATH` and not a hardcoded path?**

`$CI_CONFIG_PATH` is the actual path to the current pipeline's configuration file. Projects can name their CI file differently (e.g., `.gitlab/ci/main.yml`). Checking the variable instead of hardcoding `.gitlab-ci.yml` makes the compliance job work regardless of the project's CI file location.

**The limitation of this approach:**

A developer could satisfy the check by adding `# Security/SAST` as a comment without actually including the template. A more robust check uses `CI_JOB_STATUS` from a previous run, or validates the running job list via the GitLab API. For the training lab, the grep approach demonstrates the concept.
