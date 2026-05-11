# Trainer Notes — Module 00: Environment Setup

> **Pre-session:** Complete everything in TRAINER_GUIDE.md Part 2 before students arrive.  
> **This session's goal:** Every student can `git push` to their forked project and sees a pipeline start.

---

## Before Students Arrive (15 min before)

1. Write the following on the whiteboard or in your slide:
   ```
   Training project: https://gitlab.com/<your-group>/gitlab-ultimate-lab
   Fork this into your personal namespace when prompted.
   ```

2. Have this URL ready to paste/share: `https://gitlab.com/<your-group>/gitlab-ultimate-lab`

3. Open your own forked project in a browser tab so you can demo each step live.

---

## Step-by-Step Facilitation Script

### Pre-Session Checklist (student self-check, 5 min)

Say: *"Before we begin — check these four things. Raise your hand if anything is missing and I'll help you right now."*

Walk the room as students check. The most common missing item: SSH key not added.

**If a student doesn't have an SSH key:**
```bash
# Run these commands in their terminal:
ssh-keygen -t ed25519 -C "their-email@example.com"
# Press Enter for all prompts (accept default path, no passphrase for training)
cat ~/.ssh/id_ed25519.pub
# This outputs the public key — they copy it

# Then in GitLab:
# User Settings → SSH Keys → Add new key → paste the key → Add key
# Expiry date: set to end of today

# Verify it works:
ssh -T git@gitlab.com
# Expected response: "Welcome to GitLab, @username!"
```

> **Time limit:** SSH setup should take under 3 minutes per student. If it's taking longer, let them continue on their laptop independently and move to the group instruction.

---

### Step 1 — Verify License Tier

**What to say:** *"The features we're using today — SAST, DAST, Dependency Scanning, Epics, DORA — they're all locked to GitLab Ultimate. If your account shows Free or Premium, 80% of today's labs won't work. Let's check now."*

Navigate with students: **Your avatar (top-right) → Your groups → [training group] → Settings → Billing**

**What they should see:** A badge showing "Ultimate" or "GitLab Ultimate (trial)."

**If they see Free or Premium:**
- If they're in your training group: Group → Settings → Billing → Start Ultimate trial
- If they're in a personal namespace: go to their personal project, not the group project

---

### Step 2 — Fork the Training Project

**What to say:** *"I'm about to share a URL. Open it in your browser. You'll see a Node.js application. You're going to fork it — that means create your own copy to work in. Don't clone it yet — fork first, then clone."*

Share the URL: `https://gitlab.com/<your-group>/gitlab-ultimate-lab`

**Demo this step on screen:**
1. Click the **Fork** button (top-right of the project page)
2. Under "Select a namespace" — choose your personal username (not a group)
3. Scroll down → **Fork project**
4. You'll land in your fork: `https://gitlab.com/<your-username>/gitlab-ultimate-lab`

**What to say while they do this:** *"The project you're forking has a few things built into it intentionally. There's a Node.js app, there's a dependency with a known security vulnerability — lodash version 4.17.4 — and the Docker base image is an end-of-life version of Node. These are there so our security scanners have something to find. Everything is deliberate."*

**Clone step — demo this:**
```bash
# In their terminal:
git clone git@gitlab.com:<their-username>/gitlab-ultimate-lab.git
cd gitlab-ultimate-lab

# Verify:
ls
# Should see: app/ api/ scripts/ tests/ package.json Dockerfile .gitlab-ci.yml README.md
```

**Common error:** `Permission denied (publickey)` — their SSH key isn't working.
Fix: Re-run the SSH key setup from the pre-session checklist above.

---

### Step 3 — Configure SSH Key

If students didn't have an SSH key already, they did this in the pre-session checklist. If they did, skip to Step 4.

---

### Step 4 — Configure Git Identity

**What to say:** *"This is required for git commits to show your name and email in the project history. GitLab uses this to link commits to your account."*

```bash
git config --global user.name "Their Name"
git config --global user.email "their-email@example.com"

# Verify
git config --list | grep user
# Should show user.name and user.email
```

---

### Step 5 — Platform Orientation (Trainer-Led Walk-Through)

**Time: 10 minutes.** You are screen-sharing and walking students through the UI. Students should follow along in their own forked project.

Work through each row of the table. Here's the script for each:

**Your project:**
*"This is your working repository for the day. The left sidebar is how you navigate everything. Build, Secure, Plan, Analyze, Deploy — these are the four pillars we're covering. Right now the project is minimal. By end of day, it'll have security scanning, approval gates, and DORA tracking."*

**CI/CD Pipelines (Build → Pipelines):**
*"Pipelines are sequences of automated jobs. Every time you push code, GitLab starts a pipeline. Right now you have one pipeline from when I first pushed the sample project. Click it — you'll see a `unit-tests` job and a `build-image` job. These are just the starting point. By Module 01, you'll have 6 more jobs: SAST, Dependency Scanning, Secret Detection, Container Scanning, DAST, and a compliance check."*

*Navigate to it: project left sidebar → **Build** → **Pipelines** → click the most recent pipeline → show the job list*

**Security Dashboard (Secure → Vulnerability Report):**
*"This is currently empty because we haven't turned on the security scanners yet. In Module 01, you'll add them to your pipeline, run it, and come back here. By then, this page will have findings — at minimum a SQL injection finding in the auth code, and a lodash vulnerability in the dependencies."*

**Issue Board / Epics (Group → Plan → Epics):**
*"Important navigation point: Epics live at the Group level, not the project level. This is a key distinction. If you're looking for Epics and can't find them, you're probably in the Project view, not the Group view. Navigate to the Group: click your group name in the breadcrumb at the top."*

**Value Stream Analytics (Group → Analyze → Value stream analytics):**
*"This is also Group level. Right now it's empty because there's no historical data. We'll come back to this in Module 03."*

**Runners (Project → Settings → CI/CD → Runners):**
*"Runners are the machines that execute your pipeline jobs. GitLab provides shared runners that you can use for free. In Module 04, we'll optionally register our own runner. For now, just notice that shared runners are listed here — those are the ones running your pipelines."*

---

### GitLab Ultimate Four Pillars — Teaching Notes

**What to say when presenting the diagram:**

*"This is the mental model for the whole day. GitLab Ultimate has four capabilities: Security (scanners), Planning (Epics, Roadmaps), CI/CD (pipeline governance), and Analytics (DORA, Value Stream).*

*The key insight — and this is what makes Ultimate different from stringing together five separate tools — is that all four share one data model. Let me give you a concrete example:*

*You push code. The pipeline runs SAST and finds a SQL injection vulnerability. GitLab doesn't just log it — it creates a GitLab Issue automatically, pre-populated with the CVE details. That Issue can be linked to an Epic on your Roadmap. When a developer fixes the vulnerability and merges the MR, the Issue closes automatically. That closure is a deployment. That deployment updates your DORA Lead Time metric.*

*None of that required any glue code or API webhooks. It's one system.*

*If you've been using Jira + Jenkins + Snyk + Tableau, that's four separate systems with four data models and four places to check. GitLab Ultimate is one."*

---

### Prediction Question — Answer Key

**Question:** *"If a new critical vulnerability is discovered in a dependency your pipeline already scanned last week — what would you expect GitLab to do automatically? What would require a human?"*

**Model answer (share this after students have written their own):**

*Automatic:*
- When GitLab's advisory database is updated with the new CVE (typically within 24 hours of NVD publication), the next pipeline run on your project will flag it as a new finding in the Vulnerability Report
- GitLab may also send a notification/alert depending on group-level notification settings

*Requires a human:*
- Triaging the finding: confirming it's a real risk (not a false positive), setting the status to "Confirmed"
- Creating an Issue if there isn't one (though GitLab can auto-create it)
- Deciding the remediation priority and due date
- Actually upgrading the dependency
- Reviewing and approving the MR that contains the fix

---

## Common Student Questions in This Session

**"What's the difference between a GitLab group and a project?"**
> A Group is a container for projects (like a folder in the file system). Projects contain code, pipelines, and issues. Groups contain projects and also group-level things like Epics, Roadmaps, and group-level analytics. You can have a group named "Platform Team" that contains 5 projects: frontend, backend, infra, mobile, docs.

**"Do I need to pay for GitLab Ultimate?"**
> For this training, your license is covered by the trial I activated on the training group. For your production use, GitLab Ultimate is a paid tier. The trial gives you 30 days free. After that, your admin will need to decide on licensing.

**"Can I use HTTPS instead of SSH for cloning?"**
> Yes. Use: `git clone https://gitlab.com/<username>/gitlab-ultimate-lab.git` and enter your GitLab username and a Personal Access Token (not your password) when prompted. SSH is recommended because it doesn't require entering credentials on every push.

**"Why Node.js? I work with Python/Java/Go."**
> The application language doesn't change the GitLab features we're learning. The SAST scanners, Dependency Scanning, and pipeline configuration work the same way across languages. The sample app is Node.js because it's small and has clear, visible vulnerabilities. Your real work will look different but the GitLab configuration is identical.

---

## Timing Guide

| Activity | Time |
|---|---|
| Pre-session checklist (SSH keys, git version) | 5 min |
| Steps 1–4 (license, fork, SSH, git identity) | 10 min |
| Step 5 — Platform Orientation (trainer-led) | 10 min |
| Prediction Question + brief discussion | 5 min |
| **Total** | **30 min** |

---

## If You're Running Behind

Cut the platform orientation to just three landmarks: Pipelines, Vulnerability Report, and Epics. Students will navigate the rest organically in later labs. The critical thing to have done before Module 01 starts: every student has a forked project and can `git push` successfully.
