# Trainer Guide — GitLab Ultimate 1-Day Intensive

> **Read this first.** This guide tells you everything you need to do before students arrive, what to say in each session, and how to recover when things go wrong. No GitLab experience is assumed.

---

## Part 1 — What You Need Before the Day

### Accounts and Licenses

**You need a GitLab.com account** (or a Self-Managed GitLab instance with Ultimate). If you don't have one:
1. Go to `https://gitlab.com/users/sign_up`
2. Sign up with your work email
3. Verify your email address

**You need a GitLab Ultimate license.** To activate a free 30-day trial:
1. Log in to GitLab.com
2. Click your avatar (top right) → **New group**
3. Name the group (e.g., `training-cohort-may-2025`)
4. After creating it: Group → **Settings** → **Billing** → **Start Ultimate trial**
5. Confirm you see **Ultimate** in the billing page before training day

> If your company already has a GitLab Ultimate license, ask your GitLab admin to add you as an Owner of a training group.

---

## Part 2 — Day-Before Setup (Complete the Evening Before)

Allow 45–60 minutes for this. Run through it top to bottom. If anything fails, you have time to fix it.

### Step 1 — Create the Training Group

A "Group" in GitLab is a container for projects — like a folder. Students will all work inside this group.

1. Log in to `https://gitlab.com`
2. Click **+** (top navigation bar) → **New group**
3. Choose **Create group**
4. Group name: `voidinfinity-training` (or your company name + `-training`)
5. Group URL: use the same value (auto-filled)
6. Visibility level: **Private** (students will be invited individually)
7. Click **Create group**

Write down your group URL — you will share this with students: `https://gitlab.com/<your-group-name>`

### Step 2 — Push the Sample Project to GitLab

The sample project lives in the `sample-project/` folder of this repository. You need to push it to your training group so students can fork it.

```bash
# On your local machine, in the sample-project/ folder:
cd /path/to/gitlab-ultimate-training/sample-project

# Initialize as a git repo (if it isn't already)
git init
git add .
git commit -m "Initial training project setup"

# Create the project on GitLab first (via UI):
# Your GitLab group → + (New project button) → Create blank project
# Project name: gitlab-ultimate-lab
# Visibility: Private
# Uncheck "Initialize repository with a README" (we already have one)
# Click Create project
# GitLab shows you a push command — use that. It looks like:

git remote add origin git@gitlab.com:<your-group>/gitlab-ultimate-lab.git
git push -u origin main
```

**Verify:** Go to `https://gitlab.com/<your-group>/gitlab-ultimate-lab` — you should see the repository with all files.

### Step 3 — Verify the Starter Pipeline Works

This catches problems before students hit them.

1. Go to your project → **Build** → **Pipelines**
2. Click **Run pipeline** → Choose branch `main` → **Run pipeline**
3. Watch the pipeline — both `unit-tests` and `build-image` jobs should complete
4. If `unit-tests` passes (green checkmark), the Node.js app and tests work correctly
5. If `build-image` fails — check that the GitLab Container Registry is enabled: **Project → Settings → General → Visibility → Container Registry → enabled**

> If you can't get the pipeline to pass before training day, contact your GitLab admin. A non-working base pipeline will block all lab work.

### Step 4 — Set Up Your Demo Environment

You will be screen-sharing throughout the day. Set these up the night before:

1. Open a browser window with these tabs pre-loaded:
   - `https://gitlab.com/<your-group>/gitlab-ultimate-lab` (the project)
   - `https://gitlab.com/groups/<your-group>/-/epics` (Group Epics — for Module 02)
   - `https://gitlab.com/groups/<your-group>/-/roadmap` (Roadmap — for Module 02)
   - `https://gitlab.com/<your-group>/gitlab-ultimate-lab/-/analytics/ci_cd?chart=deployment-frequency` (DORA — for Module 03)
   - `https://gitlab.com/<your-group>/gitlab-ultimate-lab/-/security/vulnerability_report` (Vulnerability Report — for Module 01)

2. Open VS Code with the sample project (for Duo Code Suggestions demo in Module 03):
   ```bash
   code /path/to/sample-project
   ```
   Install the GitLab Workflow extension if not already installed:
   ```bash
   code --install-extension gitlab.gitlab-workflow
   ```

### Step 5 — Add Students to the Group (Optional — Can Do Day-of)

If you have student email addresses in advance:
1. Group → **Members** → **Invite members**
2. Enter each email address → Role: **Developer**
3. They'll receive an invitation email

If you don't have emails yet, do this during the setup session (Module 00).

### Step 6 — Verification Checklist

Run through this the morning of training:

```
[ ] GitLab group exists and shows Ultimate tier in Billing
[ ] Sample project is pushed: gitlab.com/<group>/gitlab-ultimate-lab is accessible
[ ] Pipeline runs successfully (both jobs green)
[ ] You can navigate to: Vulnerability Report, Pipelines, Epics, Roadmap, DORA Analytics
[ ] VS Code has GitLab Workflow extension installed and authenticated
[ ] You have your Personal Access Token ready (User Settings → Access Tokens → create one with 'api' scope)
[ ] Your display resolution is readable when screen-sharing (increase font size in browser)
```

---

## Part 3 — Anatomy of a Training Session

Each module follows this pattern. Once you understand it, every session feels familiar.

### The Teaching Framework

Every module opens with **The Pain** — a realistic scenario where something went wrong without the feature. **Start here.** Before showing any UI or YAML, ask students: "Has anyone experienced something like this?" Give it 30 seconds. Even one nod of recognition validates the lesson.

Then the **Mechanism** section — this is your "internal explanation" before the lab. The goal: students understand *why* the feature works, not just *how to click it*. Keep this tight — 3–5 minutes per mechanism.

Then **Labs** — hands-on. Let students work. Circulate. The most valuable learning happens when they make a mistake and fix it themselves.

Then **Prediction Questions / Exit Check** — don't skip these. They're the difference between students remembering the lesson tomorrow vs. forgetting it in 20 minutes.

### When Students Are Stuck in a Lab

1. First, ask: "What error message are you seeing?" — almost all failures produce an error message
2. Check the **Failure Modes** table at the end of each module — the most common causes are listed there
3. If it's a runner/pipeline issue, it's almost always one of: (a) wrong tag, (b) missing variable, (c) image not found
4. If it's a UI issue, navigate them to the correct path slowly: "I'm going to Group-level, not project-level..."
5. If you can't solve it in 3 minutes, note it down for the Q&A and move on — don't let one student's issue stall the group

### Time Management

| Module | Duration | Danger zone |
|---|---|---|
| 00 - Setup | 30 min | SSH key setup can take 10+ min for some students |
| 01 - Security | 90 min | SAST + Dependency Scanning labs can run long if pipelines are slow |
| 02 - Portfolio | 75 min | Epic hierarchy creation is easy to over-explain |
| 03 - Analytics | 90 min | Duo demo can go long if students want to explore |
| 04 - CI/CD | 75 min | Protected Environment lab is often confusing first-time |
| 05 - Capstone | 45 min | Students may not finish all tasks — that's okay |

If you're running behind: skip the bonus labs but keep the Exit Check questions — they're more important for retention than extra labs.

---

## Part 4 — How to Use the Solution Files

The `solutions/` folder contains:
- A `.gitlab-ci.yml` (or equivalent config file) that is the correct answer to the lab
- A `SOLUTION_NOTES.md` that explains the reasoning behind every decision

**Do NOT show students the solution files until they've attempted the lab.** The value is in the struggle.

**When to share solutions:**
- After the Exit Check at the end of each module — share the corresponding `SOLUTION_NOTES.md` as a reference
- For the capstone: share `solutions/05-capstone-lab/` only during the Q&A at the end of the day

**For yourself:** Read each `SOLUTION_NOTES.md` before delivering that module. The explanations there are what you should be able to verbalize when students ask "why?"

---

## Part 5 — Top 5 Day-of Emergencies and How to Handle Them

### 1. Pipeline jobs are stuck in "pending" and never run

**Cause:** No available runners. This happens when shared runners are at capacity.

**Fix:**
- Check Group → **Settings** → **CI/CD** → **Runners** — are any shared runners listed?
- If yes, they're just busy — wait 2–3 minutes
- If no shared runners, your group may need to enable them: Group → **Settings** → **CI/CD** → **Runners** → Enable shared runners
- Worst case: have students use the manually-registered runner from Lab 4.1c

### 2. Students can't clone the project (SSH permission denied)

**Cause:** SSH key not configured.

**Fix:** Walk through Module 00 Step 3 with them:
```bash
ssh-keygen -t ed25519 -C "their-email@example.com"
cat ~/.ssh/id_ed25519.pub
# Copy this → GitLab → User Settings → SSH Keys → Add key
ssh -T git@gitlab.com  # Should say "Welcome to GitLab"
```

### 3. A security scanner job fails with "image pull failed"

**Cause:** The GitLab runner can't reach the GitLab container registry.

**Fix:** Check if the runner has internet access. For GitLab.com shared runners, this should always work. If using self-hosted runners, ensure the host machine can reach `registry.gitlab.com`.

### 4. DORA metrics show 0 after deployment

**Cause:** Almost always one of: (a) environment not named exactly `production`, or (b) pipeline hasn't been given time to process.

**Fix:** Check `.gitlab-ci.yml` for `environment: name: production` (exact case). Then wait 2 minutes and refresh. If still 0, check that the deploy job actually succeeded (green, not yellow/blocked).

### 5. Duo Chat / Code Suggestions not responding

**Cause:** Token expired or Duo seat not assigned.

**Fix:**
1. Check that the GitLab Workflow extension shows a connected state (GitLab icon in VS Code sidebar)
2. If not connected: VS Code → Command Palette (`Ctrl+Shift+P`) → "GitLab: Authenticate"
3. If that fails, create a new Personal Access Token (User Settings → Access Tokens) and paste it in
4. If Duo seats are the issue: Group → **Settings** → **GitLab Duo** → check seat assignment

---

## Part 6 — Glossary for First-Time GitLab Trainers

These terms come up constantly. Know them before the session starts.

| Term | Plain-language explanation |
|---|---|
| **Group** | A folder that contains projects and teams. Epics, roadmaps, and analytics live here. |
| **Project** | A repository. Code, pipelines, and issues live here. |
| **Pipeline** | A sequence of automated jobs triggered by a git push. |
| **Job** | One step in a pipeline (e.g., "run tests", "scan for vulnerabilities"). |
| **Runner** | The machine that executes pipeline jobs. GitLab-hosted runners are provided; self-hosted are yours. |
| **SAST** | Static Application Security Testing — scanning source code for vulnerability patterns without running it. |
| **DAST** | Dynamic Application Security Testing — sending real HTTP requests to a live app to find runtime vulnerabilities. |
| **MR (Merge Request)** | A request to merge code from one branch to another. The main unit of code review. Equivalent to GitHub's Pull Request. |
| **Epic** | A large body of work (weeks–months) that lives at Group level and contains Issues. |
| **DORA Metrics** | Four metrics (Deployment Frequency, Lead Time, Change Failure Rate, Time to Restore) that measure engineering delivery performance. |
| **Compliance Framework** | A group-level policy that injects required pipeline jobs into every project's pipeline, overriding project-level configuration. |
| **Protected Environment** | A production environment that requires human approval before any deployment can proceed. |
| **CODEOWNERS** | A file that defines who must approve changes to specific files/directories. |
| **Value Stream Analytics** | A tool that measures how long work spends in each stage from idea to production. |
| **GitLab Duo** | GitLab's suite of AI features: Code Suggestions, Duo Chat, vulnerability explanation, MR summaries. |
