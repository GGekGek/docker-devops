#!/usr/bin/env bash
# Run: bash scripts/td05-checkpoint.sh 2>&1 | tee evidence/TD05/checkpoint.txt
set -euo pipefail
trap 'echo "FAILED at line $LINENO: $BASH_COMMAND" >&2' ERR
cd "$(dirname "${BASH_SOURCE[0]}")/.."
set -a; . scripts/course-env.sh; . ./release.env; set +a
P=docker-delivery
SECRET_FILE=/run/secrets/postgres_password
OUT=evidence/TD05

cid() { docker compose -p "$P" ps -q "$1"; }

test "$(docker inspect --format '{{.Config.Image}}' "$(cid delivery-api)")" = "$(cat "$OUT/scanned-digest.txt")"
echo "ok: running API image equals the scanned digest"
bash scripts/smoke.sh
bash scripts/regression.sh
if [ -f scripts/verify_runtime_contract.sh ]; then
  bash scripts/verify_runtime_contract.sh
else
  echo "BLOCKED: scripts/verify_runtime_contract.sh not found"
fi

for s in delivery-api proxy; do
  c="$(cid "$s")"   # resolved again: the regression may have recreated the API
  test "$(docker inspect --format '{{.HostConfig.ReadonlyRootfs}}' "$c")" = true
  docker inspect --format '{{json .HostConfig.CapDrop}}' "$c" | grep -q 'ALL'
  echo "ok: $s root is read-only and ALL capabilities are dropped"
done

api="$(cid delivery-api)"
test "$(docker exec "$api" id -u)" = 10001
docker exec "$api" test -r "$SECRET_FILE"
echo "ok: API uid 10001 can read $SECRET_FILE"

set +e
docker exec --user 0 "$api" touch /app/td05-checkpoint-denied > "$OUT/checkpoint-denied.txt" 2>&1
st=$?
set -e
printf 'exit_code=%s\n' "$st" >> "$OUT/checkpoint-denied.txt"
cat "$OUT/checkpoint-denied.txt"
if [ "$st" -eq 0 ]; then
  docker exec --user 0 "$api" rm -f /app/td05-checkpoint-denied
  echo "FAIL: forbidden write succeeded"
  exit 1
fi
grep -qi 'read-only file system' "$OUT/checkpoint-denied.txt"
echo "ok: root write refused because the file system is read-only"

sha256sum --check "$OUT/scanner-artifacts.sha256"
python3 - <<'CHECK'
import json
from pathlib import Path

p = Path("evidence/TD05")
sbom = json.loads((p / "sbom.cdx.json").read_text())
assert sbom["bomFormat"] == "CycloneDX" and isinstance(sbom["components"], list)
assert isinstance(json.loads((p / "vulnerabilities.json").read_text()), dict)
triage = p / "TRIAGE.md"
assert triage.exists() and triage.stat().st_size > 0, "TRIAGE.md is missing or empty"
left = triage.read_text().count("<<")
print("TRIAGE.md placeholders left:", left)
assert left == 0, "TRIAGE.md still contains <<...>> placeholders"
CHECK
printf 'PASS: allowed behavior, denied write and saved scan checks agree\n'
