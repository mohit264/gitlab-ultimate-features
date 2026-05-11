# Solution — Module 01: Security & DevSecOps

## What This Solution Contains

| File | Purpose |
|---|---|
| `.gitlab-ci.yml` | Complete pipeline with all 5 security scanners enabled |

---

## Reasoning Behind Every Decision

### Why are all `include:` templates at the top?

GitLab processes `include:` before any local job definitions. Putting it first makes it clear what external templates are active — this is a convention, not a requirement.

### Why is `security` a separate stage after `test`?

Security scanners need the code to be present and tests to have run (so test artifacts are available). Running them in parallel with unit tests would work, but making security a separate stage means a failing SAST result is visually distinct from a failing unit test — easier to triage.

### Why `SAST_EXCLUDED_PATHS: "spec, test, tests, tmp"`?

SAST on test files produces noise: test helper code deliberately uses patterns that look like vulnerabilities (e.g., passing raw strings into functions to test injection resistance). Excluding test paths reduces false positives.

### Why `SAST_ANALYZER_IMAGE_TAG: "3"` instead of `"latest"`?

`latest` means every pipeline pull of the SAST image is non-deterministic — you might get a different ruleset run-to-run, making it hard to compare results across time. Pinning to a major version (`"3"`) gets security updates within that major version while keeping results comparable.

### Why is Container Scanning configured with `needs: [build-image]`?

Container Scanning must scan a built image. Without `needs:`, GitLab may schedule the scan job before the image is built and pushed — resulting in `image not found` errors. The `needs:` directive creates an explicit dependency that enforces the correct order.

### Why `DAST_FULL_SCAN_ENABLED: "false"` in this pipeline?

A full DAST scan can take 30–60 minutes. On every MR, this is too slow. The pattern is: **passive scan on every MR** (catches misconfigured headers, information disclosure, low-hanging fruit), **full scan on a nightly schedule against main**. The nightly full-scan job is shown as a comment in the CI file.

### Why `DS_EXCLUDED_PATHS: "spec, test"`?

Same logic as SAST: dependency files in test tooling directories (e.g., a jest config that pulls in a test-only package) produce noise that isn't relevant to production risk.

### Why is Secret Detection included even though there are no secrets in the codebase?

Secret Detection runs on **git diffs**, not the current file state. It will catch a secret introduced in any future commit. Enabling it now means every push from this point forward is covered.

### The pipeline stage order matters

```
test → security → build → deploy
```

Security runs **after** tests pass. You don't want to wait for a 10-minute SAST scan if the unit tests already failed in 30 seconds. Fail fast on cheap checks first.

---

## What to Look for After This Pipeline Runs

1. **Vulnerability Report** (`Secure → Vulnerability Report`): Should show at minimum:
   - SAST: SQL injection in `app/auth/login.js`
   - Dependency Scanning: lodash 4.17.4 prototype pollution (CVE-2019-10744)
   - Container Scanning: OS CVEs from node:16-slim

2. **Pipeline view**: Security jobs run in parallel within the `security` stage — all start at the same time. Total security stage duration = longest individual scan, not sum.

3. **MR Security Widget**: Open a merge request — the widget under the diff shows new vulnerabilities introduced by that MR specifically. This is the shift-left moment.

---

## Common Mistakes in This Lab

| Mistake | Symptom | Fix |
|---|---|---|
| Adding `include:` inside a job instead of at root level | YAML parse error | `include:` is a top-level key |
| Container Scanning with no `needs:` | Job fails with "image not found" | Add `needs: [build-image]` |
| DAST with an unreachable URL | DAST job hangs then times out | Use `http://testphp.vulnweb.com` for training |
| Forgetting `when: always` on junit artifact | Test results disappear when tests fail | `when: always` preserves artifacts even on failure |
