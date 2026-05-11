#!/bin/bash
# Module 02 Solution — Create Epic/Issue hierarchy via GitLab API
# This automates what the lab does manually in the UI.
# The API calls show the exact data model behind the UI.
#
# Prerequisites:
#   export GITLAB_TOKEN="glpat-xxxxxxxxxxxxxxxxxxxx"   # Personal Access Token (api scope)
#   export GITLAB_GROUP_ID="12345"                     # Your group's numeric ID
#   export GITLAB_PROJECT_ID="67890"                   # Your project's numeric ID
#   export GITLAB_URL="https://gitlab.com"             # Or your self-managed URL
set -euo pipefail

: "${GITLAB_TOKEN:?Set GITLAB_TOKEN to a Personal Access Token with api scope}"
: "${GITLAB_GROUP_ID:?Set GITLAB_GROUP_ID to your group's numeric ID}"
: "${GITLAB_PROJECT_ID:?Set GITLAB_PROJECT_ID to your project's numeric ID}"
GITLAB_URL="${GITLAB_URL:-https://gitlab.com}"

API="${GITLAB_URL}/api/v4"
AUTH="-H \"PRIVATE-TOKEN: ${GITLAB_TOKEN}\""

function create_epic() {
  local group_id="$1" title="$2" description="$3" start_date="$4" due_date="$5" parent_id="${6:-}"

  local payload="{\"title\": \"${title}\", \"description\": \"${description}\", \"start_date\": \"${start_date}\", \"due_date\": \"${due_date}\"}"
  if [[ -n "$parent_id" ]]; then
    payload="{\"title\": \"${title}\", \"description\": \"${description}\", \"start_date\": \"${start_date}\", \"due_date\": \"${due_date}\", \"parent_id\": ${parent_id}}"
  fi

  curl -s -X POST "${API}/groups/${group_id}/epics" \
    -H "PRIVATE-TOKEN: ${GITLAB_TOKEN}" \
    -H "Content-Type: application/json" \
    -d "$payload" | grep -o '"id":[0-9]*' | head -1 | grep -o '[0-9]*'
}

function create_issue() {
  local project_id="$1" title="$2" description="$3" epic_id="$4" weight="$5"

  curl -s -X POST "${API}/projects/${project_id}/issues" \
    -H "PRIVATE-TOKEN: ${GITLAB_TOKEN}" \
    -H "Content-Type: application/json" \
    -d "{\"title\": \"${title}\", \"description\": \"${description}\", \"epic_id\": ${epic_id}, \"weight\": ${weight}}" \
    | grep -o '"iid":[0-9]*' | head -1 | grep -o '[0-9]*'
}

echo "=== Creating Epic Hierarchy: Platform Reliability Initiative ==="

QUARTER_START=$(date -d "$(date +%Y-%m-01)" +%Y-%m-%d 2>/dev/null || date -v1d +%Y-%m-%d)
QUARTER_END=$(date -d "$(date +%Y-%m-01) +3 months -1 day" +%Y-%m-%d 2>/dev/null || date -v+3m -v-1d +%Y-%m-%d)

echo "Quarter: ${QUARTER_START} → ${QUARTER_END}"

# Parent Epic
echo "Creating parent Epic..."
PARENT_ID=$(create_epic "$GITLAB_GROUP_ID" \
  "Platform Reliability Initiative" \
  "Improve platform reliability from 99.5% to 99.9% SLA.\n\nThree workstreams: Observability, Incident Response, Capacity." \
  "$QUARTER_START" "$QUARTER_END")
echo "  Created parent Epic #${PARENT_ID}"

# Child Epic: Observability Stack
echo "Creating child Epic: Observability Stack..."
OBS_ID=$(create_epic "$GITLAB_GROUP_ID" \
  "Observability Stack" \
  "Deploy Prometheus, Grafana, and alerting to enable proactive incident detection." \
  "$QUARTER_START" "$(date -d "${QUARTER_START} +6 weeks" +%Y-%m-%d 2>/dev/null || date -v+6w +%Y-%m-%d)" \
  "$PARENT_ID")
echo "  Created Epic #${OBS_ID}"

echo "Creating issues for Observability Stack..."
create_issue "$GITLAB_PROJECT_ID" "Deploy Prometheus" "Set up Prometheus scraping for all services. Expose /metrics endpoint on app." "$OBS_ID" 3
create_issue "$GITLAB_PROJECT_ID" "Configure Grafana dashboards" "Create dashboards for: request rate, error rate, latency (RED method)." "$OBS_ID" 2
create_issue "$GITLAB_PROJECT_ID" "Set up alerting rules" "Define alert thresholds and PagerDuty routing rules." "$OBS_ID" 2

# Child Epic: Incident Response
echo "Creating child Epic: Incident Response..."
IR_ID=$(create_epic "$GITLAB_GROUP_ID" \
  "Incident Response" \
  "Define and document the process for detecting, escalating, and resolving incidents." \
  "$QUARTER_START" "$(date -d "${QUARTER_START} +4 weeks" +%Y-%m-%d 2>/dev/null || date -v+4w +%Y-%m-%d)" \
  "$PARENT_ID")
echo "  Created Epic #${IR_ID}"

echo "Creating issues for Incident Response..."
create_issue "$GITLAB_PROJECT_ID" "Define on-call rotation" "Set up PagerDuty escalation policy and on-call schedule for 2 engineers." "$IR_ID" 1
create_issue "$GITLAB_PROJECT_ID" "Create runbooks for top 5 alerts" "Write runbooks for: high latency, DB connection exhaustion, OOM, disk full, cert expiry." "$IR_ID" 3

# Child Epic: Capacity Planning
echo "Creating child Epic: Capacity Planning..."
CAP_ID=$(create_epic "$GITLAB_GROUP_ID" \
  "Capacity Planning" \
  "Understand current resource utilization and define auto-scaling policies." \
  "$(date -d "${QUARTER_START} +6 weeks" +%Y-%m-%d 2>/dev/null || date -v+6w +%Y-%m-%d)" \
  "$QUARTER_END" \
  "$PARENT_ID")
echo "  Created Epic #${CAP_ID}"

echo "Creating issues for Capacity Planning..."
create_issue "$GITLAB_PROJECT_ID" "Audit current resource usage" "Review CPU, memory, and database utilization for the last 90 days using Prometheus data." "$CAP_ID" 2
create_issue "$GITLAB_PROJECT_ID" "Define auto-scaling policies" "Configure HPA for app pods: target 60% CPU utilization, min 2, max 10 replicas." "$CAP_ID" 3

echo ""
echo "=== Setup complete ==="
echo "View your Roadmap: ${GITLAB_URL}/groups/<your-group>/-/roadmap"
echo ""
echo "Next steps:"
echo "  1. Set health status on child Epics (UI only, not available via API in all GitLab versions)"
echo "  2. Configure Value Stream Analytics: Group → Analyze → Value stream analytics"
