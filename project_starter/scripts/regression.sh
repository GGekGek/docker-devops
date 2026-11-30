#!/usr/bin/env bash
# Persistence regression: the TD3 item and marker must still be there, unchanged,
# through the Compose proxy. Adjust the cd if this file does not live in scripts/.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

set -a
. scripts/course-env.sh
. ./release.env
set +a

PROJECT=docker-delivery
BASE=http://127.0.0.1:8080
ITEM_ID="$(cat evidence/TD03/persist/item-id.txt)"
MARKER="$(cat evidence/TD03/persist/marker.txt)"

fail() {
  echo "REGRESSION FAILED: $1" >&2
  exit 1
}

# 1. The item saved in TD3, read through the proxy, must equal the TD3 observation
#    taken after the containers were replaced (status line first, then the JSON body).
body="$(curl --fail --silent --show-error --max-time 5 "$BASE/api/items/$ITEM_ID")"
python3 - "$body" evidence/TD03/persist/after-item.txt <<'PY' || fail "API item differs from the TD3 observation"
import json, sys
current = json.loads(sys.argv[1])
saved = json.loads(open(sys.argv[2]).read().split("\n", 1)[1])
assert current == saved, (current, saved)
print("API item matches the TD3 observation: id", current["id"], current["name"])
PY

# 2. The rows carrying the TD3 marker, queried in PostgreSQL, must equal the TD3 row output.
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
Q="SELECT id, name, created_at FROM items WHERE name = '$MARKER';"
docker compose -p "$PROJECT" exec -T -e PGTZ=UTC postgres psql -X -U delivery -d delivery -c "$Q" > "$tmp"
diff -u evidence/TD03/persist/after-row.txt "$tmp" || fail "database rows differ from the TD3 observation"
echo "database rows match the TD3 observation"

# 3. Same API image digest as release.env.
api_cid="$(docker compose -p "$PROJECT" ps -q delivery-api)"
[ "$(docker inspect "$api_cid" --format '{{.Config.Image}}')" = "$DELIVERY_API_IMAGE" ] || fail "API image differs from release.env"
echo "API image is $DELIVERY_API_IMAGE"

# 4. Loopback-only publication: only the proxy, only on 127.0.0.1.
[ "$(docker compose -p "$PROJECT" port proxy 8080)" = "127.0.0.1:8080" ] || fail "proxy is not published on 127.0.0.1:8080 only"
for s in delivery-api postgres; do
  [ -z "$(docker port "$(docker compose -p "$PROJECT" ps -q "$s")")" ] || fail "$s publishes a host port"
done
echo "only the proxy is published, on 127.0.0.1:8080"

echo "ALL REGRESSION CHECKS PASSED"