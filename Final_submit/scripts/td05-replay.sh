#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
set -a; . scripts/course-env.sh; . ./release.env; set +a

P=docker-delivery
OUT=evidence/TD05
prefix="$(git rev-parse --show-prefix)"
known_good_sha="$(cat evidence/TD04/known-good-sha.txt)"
test -n "$known_good_sha"
git cat-file -e "$known_good_sha^{commit}"

stop_here() { echo "STOP: $1" >&2; exit 1; }

api_id="$(docker compose -p "$P" ps -q delivery-api)"
[ -n "$api_id" ] || stop_here "the stack is not running"
[ "$(docker inspect "$api_id" --format '{{.HostConfig.ReadonlyRootfs}}')" = true ] || stop_here "the hardened definition is not the active one"
if [ -n "$(git status --porcelain -- compose.yaml nginx/nginx.conf)" ]; then
  stop_here "commit the hardened compose.yaml first so that returning to it is reproducible"
fi
git rev-parse HEAD > "$OUT/hardened-sha.txt"
echo "known-good definition: $known_good_sha"
echo "hardened definition  : $(cat "$OUT/hardened-sha.txt")"

record() {   # usage: record <file>; one line per service, no secret values
  local s id
  for s in proxy delivery-api postgres; do
    id="$(docker compose -p "$P" ps -q "$s")"
    docker inspect "$id" --format 'service='"$s"' id={{.Id}} user={{.Config.User}} readonly={{.HostConfig.ReadonlyRootfs}} capdrop={{json .HostConfig.CapDrop}} security={{json .HostConfig.SecurityOpt}} image={{.Config.Image}}'
  done > "$1"
  cat "$1"
}
volumes_now() { docker volume ls --filter label=course.lab=TD03 --format '{{.Name}}' | sort; }

echo "== before the replay =="
record "$OUT/replay-before-controls.txt"
volumes_now > "$OUT/replay-volumes-before.txt"

rollback_dir="$(mktemp -d)"
rmdir "$rollback_dir"
changed=0
returned=0
cleanup() {
  local st=$?
  if [ "$changed" = 1 ] && [ "$returned" != 1 ]; then
    echo "Failure or interruption: restoring the current hardened definition" >&2
    docker compose -p "$P" up --detach --no-build --force-recreate --wait --wait-timeout 120 >&2 \
      || echo "RESTORE FAILED: rerun the hardened up command by hand; do not delete any volume" >&2
  fi
  if [ -d "$rollback_dir" ]; then git worktree remove --force "$rollback_dir" >/dev/null 2>&1 || true; fi
  exit "$st"
}
trap cleanup EXIT

git worktree add --detach "$rollback_dir" "$known_good_sha"
kg="$rollback_dir/${prefix}compose.yaml"
test -f "$kg" || stop_here "no compose.yaml at ${prefix} in the known-good commit"

echo "== definition differences, known-good -> hardened =="
diff -u "$kg" compose.yaml > "$OUT/definition-diff.txt" || true
diff -u "$rollback_dir/${prefix}nginx/nginx.conf" nginx/nginx.conf > "$OUT/nginx-diff.txt" || true
docker compose -p "$P" -f "$kg" config > "$OUT/known-good-resolved.yaml"
docker compose -p "$P" config > "$OUT/hardened-resolved-current.yaml"
cat "$OUT/definition-diff.txt"
if [ -s "$OUT/nginx-diff.txt" ]; then echo "nginx.conf: DIFFERS (see nginx-diff.txt)"; else echo "nginx.conf: identical"; fi

echo "== replaying the known-good definition =="
docker compose -p "$P" -f "$kg" config --quiet
changed=1
docker compose -p "$P" -f "$kg" up --detach --no-build --force-recreate --wait --wait-timeout 120
record "$OUT/known-good-controls.txt"
bash scripts/smoke.sh 2>&1 | tee "$OUT/known-good-smoke.txt"

echo "== returning to the hardened definition =="
docker compose -p "$P" up --detach --no-build --force-recreate --wait --wait-timeout 120
returned=1
[ "$(docker inspect "$(docker compose -p "$P" ps -q delivery-api)" --format '{{.HostConfig.ReadonlyRootfs}}')" = true ] || stop_here "hardened definition is not active after the return"
record "$OUT/returned-controls.txt"
bash scripts/smoke.sh 2>&1 | tee "$OUT/returned-hardened-smoke.txt"
bash scripts/regression.sh 2>&1 | tee "$OUT/returned-hardened-regression.txt"

volumes_now > "$OUT/replay-volumes-after.txt"
if cmp -s "$OUT/replay-volumes-before.txt" "$OUT/replay-volumes-after.txt"; then echo "TD03 named volumes unchanged"; else echo "STOP: the TD03 volume list changed" >&2; exit 1; fi
docker compose -p "$P" ps | tee "$OUT/returned-ps.txt"
echo "Replay finished: the hardened definition is active again."
