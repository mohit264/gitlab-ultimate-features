# GitLab Ultimate Lab — Sample Project

> **For students:** Fork this project into your personal GitLab namespace before any lab begins.  
> **For trainers:** This is the base project. The `main` branch is the intentionally-broken starting point.

---

## What This Project Is

A minimal Node.js/Express application built with **intentional vulnerabilities and weaknesses**. Every lab module uses this project as its target. The vulnerabilities are real and detectable — you will see them in GitLab's scanners.

### Known Issues (by design)

| Issue | Location | Detected by |
|---|---|---|
| SQL injection in login endpoint | `app/auth/login.js:9` | SAST |
| Prototype pollution risk via lodash 4.17.4 | `package.json` | Dependency Scanning |
| EOL base image (`node:16-slim`) | `Dockerfile` | Container Scanning |
| Weak JWT secret fallback | `app/auth/middleware.js:4` | SAST / Secret Detection |

---

## Project Structure

```
sample-project/
├── app/
│   ├── index.js           — Express app entry point
│   ├── db.js              — SQLite database wrapper
│   ├── auth/
│   │   ├── login.js       — Login handler (SQL injection here)
│   │   └── middleware.js  — JWT verification
│   └── payments/
│       └── payment.js     — Payment processing (uses lodash)
├── api/
│   └── openapi.yml        — OpenAPI 3.0 spec (for API Fuzz Testing lab)
├── scripts/
│   └── deploy.sh          — Deployment script stub
├── tests/
│   └── app.test.js        — Jest unit tests (outputs junit.xml)
├── .gitlab-ci.yml         — Starter pipeline (build + test only — intentionally incomplete)
├── CODEOWNERS             — Starter ownership file
├── Dockerfile             — Uses node:16-slim (EOL, has CVEs — intentional)
├── package.json           — lodash 4.17.4 (vulnerable — intentional)
└── .env.example           — Environment variable template
```

---

## Quick Start (Local)

```bash
git clone git@gitlab.com:<your-username>/gitlab-ultimate-lab.git
cd gitlab-ultimate-lab
npm install
npm test
node app/index.js
# App runs at http://localhost:3000
```

---

## API Endpoints

| Method | Path | Auth | Description |
|---|---|---|---|
| GET | `/health` | None | Health check |
| POST | `/auth/login` | None | Login with username/password |
| POST | `/payments` | Bearer JWT | Process a payment |

---

## Lab Progression

Each module adds to this project. By the end of the day, `main` will have:
- All security scanners enabled
- DORA-tracked production environment
- Protected environment with approval gates
- CODEOWNERS enforced on auth and payment code
- Multi-level Epic tracking the remaining vulnerabilities
