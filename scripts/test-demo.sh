#!/usr/bin/env bash
# Checks from outside Azure's network that every Lakeside service answers inside the VM.
set -uo pipefail
RG=rg-alz-spoke-lakeside
VM=vm-alz-lakeside-demo
HERE="$(cd "$(dirname "$0")" && pwd)"

OUT=""
for i in 1 2 3 4 5 6; do
  if OUT=$(az vm run-command invoke -g "$RG" -n "$VM" --command-id RunShellScript \
      --scripts @"$HERE/vm-check.sh" --query "value[0].message" -o tsv 2>&1); then
    break
  fi
  echo "VM agent not ready, retry $i/6"; sleep 30
done

echo "$OUT"
echo "$OUT" | grep -q "port 3000 ->" || { echo "FAIL: no answer from the VM"; exit 1; }
echo "$OUT" | grep -q "HTTP 000" && { echo "FAIL: at least one service does not answer"; exit 1; }
echo "OK: all checked services answer"
