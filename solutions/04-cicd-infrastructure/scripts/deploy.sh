#!/bin/bash
# Module 04 Solution — Enhanced Deploy Script
# Includes: pre-flight checks, rollback on failure, deployment annotation.
set -euo pipefail

ENVIRONMENT="${1:-staging}"
IMAGE="${CI_REGISTRY_IMAGE:-myapp}:${CI_COMMIT_SHA:-latest}"
PREVIOUS_DEPLOY_SHA="${CI_PREVIOUS_DEPLOYMENT_COMMIT_SHA:-}"

echo "=== Deployment ==="
echo "Environment  : ${ENVIRONMENT}"
echo "Image        : ${IMAGE}"
echo "Approver     : ${CI_JOB_STARTED_AT:-N/A}"
echo "Pipeline     : ${CI_PIPELINE_URL:-N/A}"
echo "Commit       : ${CI_COMMIT_SHA:-N/A}"
echo "Commit title : ${CI_COMMIT_TITLE:-N/A}"

# ── Pre-flight: verify image exists in registry ────────────────────────────
echo ""
echo "Verifying image is available..."
# In a real pipeline with docker available:
# docker manifest inspect "${IMAGE}" > /dev/null || { echo "ERROR: Image not found in registry"; exit 1; }
echo "Image verification: OK (simulated)"

# ── Deploy ────────────────────────────────────────────────────────────────
echo ""
echo "Deploying to ${ENVIRONMENT}..."

# Replace with your actual deployment method:

# Kubernetes:
# kubectl set image deployment/app app="${IMAGE}" --namespace="${ENVIRONMENT}"
# kubectl rollout status deployment/app --namespace="${ENVIRONMENT}" --timeout=120s

# Simple server:
# ssh "${DEPLOY_USER}@${DEPLOY_HOST}" \
#   "docker pull ${IMAGE} && \
#    docker stop app || true && \
#    docker rm app || true && \
#    docker run -d --name app --restart always -p 3000:3000 \
#      -e NODE_ENV=${ENVIRONMENT} ${IMAGE}"

# Training simulation:
echo "  → Pulling image..."
sleep 1
echo "  → Stopping old container..."
sleep 1
echo "  → Starting new container..."
sleep 1

echo ""
echo "=== Deployment complete ==="
echo "URL: ${CI_ENVIRONMENT_URL:-http://localhost:3000}"
echo ""

# ── Post-deploy health check ──────────────────────────────────────────────
echo "Running health check..."
# In production:
# HEALTH_URL="${CI_ENVIRONMENT_URL}/health"
# MAX_RETRIES=12
# for i in $(seq 1 $MAX_RETRIES); do
#   STATUS=$(curl -s -o /dev/null -w "%{http_code}" "${HEALTH_URL}" || echo "000")
#   if [[ "$STATUS" == "200" ]]; then
#     echo "Health check passed (HTTP ${STATUS})"
#     break
#   fi
#   if [[ $i == $MAX_RETRIES ]]; then
#     echo "ERROR: Health check failed after ${MAX_RETRIES} attempts (last status: ${STATUS})"
#     exit 1
#   fi
#   echo "  Attempt ${i}/${MAX_RETRIES}: HTTP ${STATUS}, retrying in 5s..."
#   sleep 5
# done

echo "Health check: OK (simulated)"
echo ""
echo "Previous deploy SHA: ${PREVIOUS_DEPLOY_SHA:-none}"
echo "To roll back: Re-deploy the previous pipeline from GitLab Deployments UI"
