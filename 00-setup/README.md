# Module 00 — Environment Setup & Platform Orientation

> **Duration:** 30 minutes  
> **Goal:** Every student has a working GitLab Ultimate environment with a sample project before Session 1 begins.

---

## Pre-Session Checklist (Complete Before Arriving)

```
[ ] GitLab account created at https://gitlab.com
[ ] Ultimate trial OR group with Ultimate license activated
[ ] Git installed locally (git --version should return 2.x+)
[ ] SSH key generated and added to GitLab
[ ] Browser: Chrome or Firefox (avoid Safari for some DevSecOps UI features)
```

---

## Step 1 — Verify Your License Tier

1. Log in to `https://gitlab.com`
2. Navigate to your **Group** → **Settings** → **Billing**
3. Confirm tier shows **Ultimate**

> **Why this matters:** SAST, DAST, Dependency Scanning, Value Stream Analytics, and Portfolio Roadmaps are **Ultimate-only**. If your tier is Free or Premium, 80% of today's labs will not work.

---

## Step 2 — Fork the Training Project

The trainer will share a **Trainer GitLab Group URL**. Every student forks the sample project into their own namespace.

```bash
# Option A: Fork via UI
# Trainer shares: https://gitlab.com/<trainer-group>/gitlab-ultimate-lab
# Click Fork → select your personal namespace

# Option B: Clone the forked repo locally after forking
git clone git@gitlab.com:<your-username>/gitlab-ultimate-lab.git
cd gitlab-ultimate-lab
```

The sample project contains:
- A Node.js application (`app/`)
- A deliberately vulnerable dependency (`package.json` includes an old lodash version)
- A starter `.gitlab-ci.yml` with a basic build job
- A sample Epic structure in Issues

---

## Step 3 — Configure SSH Key (if not done)

```bash
# Generate key (skip if you already have one)
ssh-keygen -t ed25519 -C "your-email@example.com"

# Copy the public key
cat ~/.ssh/id_ed25519.pub
```

1. Go to GitLab → **User Settings** → **SSH Keys**
2. Paste the public key
3. Set an expiry date (good practice)
4. Click **Add key**

**Verify:**
```bash
ssh -T git@gitlab.com
# Expected: Welcome to GitLab, @your-username!
```

---

## Step 4 — Configure Git Identity

```bash
git config --global user.name "Your Name"
git config --global user.email "your-email@example.com"

# Verify
git config --list | grep user
```

---

## Step 5 — Platform Orientation (Trainer-Led)

The trainer will walk through the following navigation landmarks. Open each in a tab before the session starts.

| What | Where | Why |
|---|---|---|
| Your project | `gitlab.com/<you>/gitlab-ultimate-lab` | All labs run here |
| CI/CD Pipelines | Project → **Build** → **Pipelines** | You'll trigger pipelines in every lab |
| Security Dashboard | Project → **Secure** → **Vulnerability Report** | Session 1 outcome |
| Issue Board / Epics | Group → **Plan** → **Epics** | Session 2 outcome |
| Value Stream Analytics | Group → **Analyze** → **Value Stream** | Session 3 outcome |
| Runners | Project → **Settings** → **CI/CD** → **Runners** | Session 4 outcome |

---

## GitLab Ultimate — Four Pillars (Mental Map)

```
┌─────────────────────────────────────────────────────┐
│              GitLab Ultimate Platform                 │
│                                                       │
│  ┌─────────────┐  ┌─────────────┐                   │
│  │  SECURITY   │  │  PLANNING   │                   │
│  │  (DevSecOps)│  │  (Portfolio)│                   │
│  └──────┬──────┘  └──────┬──────┘                   │
│         │                │                           │
│         └────────┬───────┘                           │
│                  │                                   │
│  ┌───────────────┴────────────────┐                  │
│  │       Unified Data Model       │                  │
│  │  (Issues, MRs, Pipelines,      │                  │
│  │   Commits, Users, Groups)      │                  │
│  └───────────────┬────────────────┘                  │
│                  │                                   │
│  ┌──────┴──────┐  ┌──────┴──────┐                   │
│  │   CI/CD     │  │  ANALYTICS  │                   │
│  │(Infrastructure│  │  (DORA,    │                   │
│  │ & Runners)  │  │  VSA, Duo)  │                   │
│  └─────────────┘  └─────────────┘                   │
└─────────────────────────────────────────────────────┘
```

The key insight: **these four pillars share one data model**. A vulnerability creates an issue. An issue closes via a merge request. A merge request triggers a pipeline. A pipeline result updates DORA lead time. You do not wire these together — they are already wired.

---

## Prediction Question — Answer Before Session 1 Starts

> "If a new critical vulnerability is discovered in a dependency your pipeline already scanned last week — what would you expect GitLab to do automatically? What would require a human?"

Write your answer down. Revisit it after Session 1.
