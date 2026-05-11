#!/bin/bash
# Deploy script stub — replace the placeholder commands with your actual deployment method.
# Called from .gitlab-ci.yml deploy jobs as: ./scripts/deploy.sh <environment>
set -euo pipefail

ENVIRONMENT="${1:-staging}"
IMAGE="${CI_REGISTRY_IMAGE:-myapp}:${CI_COMMIT_SHA:-latest}"

echo "=== Deployment started ==="
echo "Environment : ${ENVIRONMENT}"
echo "Image       : ${IMAGE}"
echo "Triggered by: ${GITLAB_USER_NAME:-unknown}"
echo "Pipeline    : ${CI_PIPELINE_ID:-unknown}"
echo "Commit      : ${CI_COMMIT_SHA:-unknown}"

# ── Option A: Kubernetes deployment ────────────────────────────────────────────
# kubectl set image deployment/app app="${IMAGE}" --namespace="${ENVIRONMENT}"
# kubectl rollout status deployment/app --namespace="${ENVIRONMENT}" --timeout=120s

# ── Option B: Docker on a remote host ──────────────────────────────────────────
# ssh "${DEPLOY_USER}@${DEPLOY_HOST}" \
#   "docker pull ${IMAGE} && docker stop app-${ENVIRONMENT} || true && \
#    docker run -d --name app-${ENVIRONMENT} -p 3000:3000 ${IMAGE}"

# ── Option C: Simple echo (used in training when no real infra is available) ───
echo "Simulating deployment to ${ENVIRONMENT}..."
sleep 2
echo "=== Deployment to ${ENVIRONMENT} complete ==="
echo "URL: ${CI_ENVIRONMENT_URL:-http://localhost:3000}"
