#!/usr/bin/env bash
# Usage: scripts/demo.sh up | down | status
# up/down start the GitHub workflow, approve the production gate as you, and follow it.
set -euo pipefail
R=bach47-lab/azure-landing-zone

run_workflow() {
  local wf=$1 run env
  gh workflow run "$wf" --repo "$R" --ref main
  sleep 8
  for i in $(seq 1 24); do
    run=$(gh run list --repo "$R" --workflow "$wf" --limit 1 --json databaseId -q '.[0].databaseId')
    env=$(gh api "repos/$R/actions/runs/$run/pending_deployments" --jq '.[0].environment.id' 2>/dev/null || true)
    [ -n "$env" ] && break
    sleep 5
  done
  [ -n "${env:-}" ] || { echo "No approval request found. Check: gh run list --repo $R"; exit 1; }
  echo "Approving run $run"
  gh api -X POST "repos/$R/actions/runs/$run/pending_deployments" --input - >/dev/null <<JSON
{"environment_ids":[$env],"state":"approved","comment":"scripts/demo.sh $1"}
JSON
  gh run watch "$run" --repo "$R" --interval 15 --exit-status
}

case "${1:-}" in
  up)     run_workflow demo-deploy.yml ;;
  down)   run_workflow demo-destroy.yml ;;
  status)
    echo "Resources in the spoke resource group:"
    az resource list -g rg-alz-spoke-lakeside --query "[].{name:name, type:type}" -o table
    echo "Public IPs in the subscription: $(az network public-ip list --query 'length(@)' -o tsv)"
    ;;
  *) echo "Usage: $0 up|down|status"; exit 1 ;;
esac
