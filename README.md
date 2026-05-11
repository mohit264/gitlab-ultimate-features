# GitLab Ultimate — 1-Day Intensive Training

> **VoidInfinity Academy** | Corporate Training Series  
> Teaching Framework: Pain → Root Cause → Mechanism → Trade-off → Failure Mode

---

## What This Repository Is

This repository is the **complete student reference** for the GitLab Ultimate 1-Day Intensive. Every module follows the same structure:

1. **Why this exists** — what was broken before
2. **How it works internally** — mechanism, not just interface
3. **Step-by-step lab** — hands-on configuration
4. **Trade-offs** — what this costs and when to NOT use it
5. **Failure modes** — the first thing that breaks and why
6. **Prediction questions** — test your mental model before moving on

---

## Training Schedule

| Time | Session | Folder |
|---|---|---|
| 09:00 – 09:30 | Environment Setup & Platform Orientation | `00-setup/` |
| 09:30 – 11:00 | Advanced Security & Compliance (DevSecOps) | `01-security-devsecops/` |
| 11:15 – 12:30 | Portfolio Management & Planning | `02-portfolio-planning/` |
| 13:15 – 14:45 | Enterprise DevOps & Analytics | `03-enterprise-devops-analytics/` |
| 15:00 – 16:15 | CI/CD & Infrastructure | `04-cicd-infrastructure/` |
| 16:15 – 17:00 | Capstone Lab & Q&A | `05-capstone-lab/` |

---

## Prerequisites

- Familiarity with Git (`clone`, `commit`, `push`, `branch`, `merge`)
- Basic CI/CD concepts (what a pipeline is, what a job is)
- GitLab Ultimate account provisioned **before the session**
- Laptop with internet access, browser, and `git` installed

---

## How to Use These READMEs

**Before each session:** Read the *Pain* and *Root Cause* sections. Come with a hypothesis about the solution.  
**During the session:** Follow the step-by-step lab. Do not copy-paste blindly — understand each flag.  
**After each section:** Answer the *Prediction Questions* without looking at notes.  
**End of day:** Complete the Capstone Lab independently.

---

## The One Mental Model for GitLab Ultimate

> GitLab Ultimate is a **single-application DevSecOps platform** where security, planning, CI/CD, and analytics are not bolt-ons — they are integrated into the same data model.

The implication: a vulnerability found by a scanner creates a GitLab Issue automatically. A merge request triggers a pipeline. A pipeline result updates DORA metrics. Everything is connected in one graph. No API glue. No context-switching.

That integration is the entire value proposition. Keep it in mind throughout the day.
