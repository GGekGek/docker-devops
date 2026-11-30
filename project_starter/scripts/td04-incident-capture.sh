#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

set -a
. scripts/course-env.sh
. ./release.env
set +a

PROJECT=docker-delivery
OUT=evidence/TD04

fail() {
  echo "STOP: $1" >&2
  exit 1
}

[ -s "$OUT/known-good-sha.txt" ] || fail "known-good-sha.txt is missing"
GOOD="$(cat "$OUT/known-good-sha.txt")"
git cat-file -e "$GOOD^{commit}" || fail "known-good commit $GOOD not found"
if [ -e "$OUT/incident-start.txt" ]; then
  fail "incident evidence already exists; move it aside, never overwrite the original failure outputs"
fi

# Keep the failed configuration and its diff against the known-good revision.
cp nginx/nginx.conf "$OUT/nginx.conf.failed"
sha256sum nginx/nginx.conf | tee "$OUT/nginx.conf.failed.sha256"
git diff "$GOOD" -- nginx/nginx.conf > "$OUT/proxy-diff.txt" || true

# Recreate only the proxy so it loads the edited file.
docker compose -p "$PROJECT" up --detach --no-build --no-deps --force-recreate proxy
sleep 3
date -u +%FT%TZ | tee "$OUT/incident-start.txt"
curl --silent --max-time 5 --dump-header "$OUT/incident-headers.txt" \
  --output "$OUT/incident-body.txt" --write-out '%{http_code}\n' \
  http://127.0.0.1:8080/healthz | tee "$OUT/incident-status.txt" || true
docker compose -p "$PROJECT" ps --all | tee "$OUT/incident-ps.txt"
docker compose -p "$PROJECT" logs --no-color --tail 80 proxy > "$OUT/incident-proxy-logs.txt" 2>&1
docker compose -p "$PROJECT" logs --no-color --tail 40 delivery-api > "$OUT/incident-api-logs.txt" 2>&1

code="$(tr -d '[:space:]' < "$OUT/incident-status.txt")"
echo "HTTP status through the proxy: $code"
if [ "$code" = 200 ]; then
  echo "NOTE: healthy response, no incident observed; do not present this as failure evidence."
fi
echo "proxy-diff.txt was saved but not displayed: write your hypothesis before reading it."
