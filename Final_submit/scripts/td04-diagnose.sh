#!/usr/bin/env bash
# Read-only checks: no "set -e" so one failing check does not hide the others.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

set -a
. scripts/course-env.sh
. ./release.env
set +a

PROJECT=docker-delivery
OUT=evidence/TD04
FRONT="${PROJECT}_frontend"

read -r -d '' PYGET <<'PY' || true
import sys, urllib.request, urllib.error
try:
    r = urllib.request.urlopen(sys.argv[1], timeout=5)
    print(r.status, r.read().decode())
except urllib.error.HTTPError as e:
    print(e.code, e.read().decode())
except Exception as e:
    print("ERROR", type(e).__name__, e)
PY

{
  echo "== service states =="
  for s in proxy delivery-api postgres; do
    cid="$(docker compose -p "$PROJECT" ps -q "$s")"
    if [ -z "$cid" ]; then echo "$s: no container"; continue; fi
    docker inspect "$cid" --format '{{.Name}} state={{.State.Status}} restarts={{.RestartCount}} health={{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}'
  done

  echo "== API inside its own container (127.0.0.1:8000) =="
  for ep in healthz readyz; do
    echo "GET /$ep -> $(docker compose -p "$PROJECT" exec -T delivery-api python -c "$PYGET" "http://127.0.0.1:8000/$ep")"
  done

  echo "== API by service name from the frontend network (bypasses the proxy) =="
  for ep in healthz readyz; do
    echo "GET /$ep -> $(docker run --rm --network "$FRONT" --label course.lab=TD04 --label course.environment=course-lab --user 10001:10001 --entrypoint python "$DELIVERY_API_IMAGE" -c "$PYGET" "http://delivery-api:8000/$ep")"
  done

  echo "== PostgreSQL readiness =="
  docker compose -p "$PROJECT" exec -T postgres pg_isready -h 127.0.0.1 -p 5432 -U delivery -d delivery

  echo "== what the proxy saw at incident time =="
  echo "status through the proxy: $(tr -d '[:space:]' < "$OUT/incident-status.txt")"
  grep -E '\[(error|crit|warn)\]|upstream' "$OUT/incident-proxy-logs.txt" | tail -n 10 || echo "no error lines in the saved proxy log"
  echo "== last API log lines at incident time =="
  tail -n 10 "$OUT/incident-api-logs.txt"
} 2>&1 | tee "$OUT/diag-pre-repair.txt"
