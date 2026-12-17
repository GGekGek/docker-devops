#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# Export the pinned image references so Compose can interpolate them.
set -a
. scripts/course-env.sh
. ./release.env
set +a

PROJECT=docker-delivery
OUT=evidence/TD04
mkdir -p "$OUT"

fail() {
  echo "STOP: $1" >&2
  exit 1
}

# --- Preconditions ---
for c in td03-delivery-api td03-postgres; do
  if docker inspect "$c" >/dev/null 2>&1; then
    fail "old container $c still exists; run td04-prepare.sh retire first (two PostgreSQL servers on one data volume can corrupt it)"
  fi
done
if [ -z "$(docker compose -p "$PROJECT" ps -q proxy)" ] && ss -tln 2>/dev/null | grep -qE '[:.]8080 '; then
  fail "host port 8080 is already in use by something else"
fi
git ls-files --error-unmatch compose.yaml nginx/nginx.conf >/dev/null || fail "compose.yaml or nginx/nginx.conf is not tracked by Git"
git diff --quiet HEAD -- compose.yaml nginx/nginx.conf db/init/001-schema.sql || fail "uncommitted changes in the stack definition; commit them first"

# --- Known-good definition ---
docker compose -p "$PROJECT" config --quiet
git rev-parse HEAD | tee "$OUT/known-good-sha.txt"

# --- Start and wait for health ---
if ! docker compose -p "$PROJECT" up --detach --no-build --wait --wait-timeout 120; then
  docker compose -p "$PROJECT" ps | tee "$OUT/ps-failed.txt"
  docker compose -p "$PROJECT" logs --no-color --tail 50 > "$OUT/startup-failure-logs.txt" 2>&1
  fail "the stack did not become healthy; see $OUT/ps-failed.txt and $OUT/startup-failure-logs.txt"
fi
docker compose -p "$PROJECT" ps | tee "$OUT/ps-healthy.txt"

# --- Baseline requests through the proxy ---
for ep in healthz readyz version; do
  curl --fail --silent --show-error --max-time 5 "http://127.0.0.1:8080/$ep" | tee "$OUT/baseline-$ep.json"
  echo
done
grep -q '"status":"ready"' "$OUT/baseline-readyz.json" || fail "/readyz did not report ready"

ITEM_ID="$(cat evidence/TD03/persist/item-id.txt)"
MARKER="$(cat evidence/TD03/persist/marker.txt)"
curl --fail --silent --show-error --max-time 5 "http://127.0.0.1:8080/api/items/$ITEM_ID" | tee "$OUT/baseline-item.json"
echo

# --- API image identity ---
api_cid="$(docker compose -p "$PROJECT" ps -q delivery-api)"
actual="$(docker inspect "$api_cid" --format '{{.Config.Image}}')"
[ "$actual" = "$DELIVERY_API_IMAGE" ] || fail "API container image differs from release.env"
{
  echo "release.env      : $DELIVERY_API_IMAGE"
  echo "container image  : $actual"
  docker inspect "$api_cid" --format 'image id         : {{.Image}}'
  docker image inspect "$DELIVERY_API_IMAGE" --format 'repo digests     : {{json .RepoDigests}}'
  docker image inspect "$DELIVERY_API_IMAGE" --format 'revision label  : {{index .Config.Labels "org.opencontainers.image.revision"}}'
  echo "recorded build sha: $(cat evidence/TD02/release-sha.txt)"
} | tee "$OUT/api-image-identity.txt"

# --- Host bindings: only the proxy publishes a port ---
{
  for s in proxy delivery-api postgres; do
    echo "== $s =="
    docker port "$(docker compose -p "$PROJECT" ps -q "$s")" || true
  done
} | tee "$OUT/ports.txt"

# --- TD3 database marker still present ---
docker compose -p "$PROJECT" exec -T postgres psql -X -U delivery -d delivery -At \
  -c "SELECT id, name FROM items WHERE name = '$MARKER' ORDER BY id;" | tee "$OUT/marker-check.txt"
grep -q "$MARKER" "$OUT/marker-check.txt" || fail "TD3 marker not found in the database"

# --- Bounded logs ---
for s in proxy delivery-api postgres; do
  docker compose -p "$PROJECT" logs --no-color --tail 50 "$s" > "$OUT/baseline-logs-$s.txt" 2>&1
done

# --- No secret in the evidence ---
if test -s .secrets/postgres_password && grep -rqF -f .secrets/postgres_password "$OUT"; then
  fail "the secret value appears under $OUT"
fi
echo "Baseline OK: known-good SHA $(cat "$OUT/known-good-sha.txt")"
