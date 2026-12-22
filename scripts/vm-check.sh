#!/usr/bin/env bash
# Runs INSIDE the demo VM (through az vm run-command). Prints containers and HTTP codes.
cloud-init status --wait >/dev/null 2>&1 || true
for i in $(seq 1 30); do
  n=$(docker ps -q 2>/dev/null | wc -l)
  [ "$n" -ge 9 ] && break
  sleep 10
done
sleep 60
docker ps --format '{{.Names}}: {{.Status}}'
for p in 9000 8110 8100 8090 8080 3020 3010 3000; do
  echo "port $p -> HTTP $(curl -s -o /dev/null -m 10 -w '%{http_code}' http://localhost:$p/)"
done
