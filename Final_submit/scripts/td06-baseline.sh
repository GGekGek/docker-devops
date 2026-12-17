#!/usr/bin/env bash
# Run: bash scripts/td06-baseline.sh 2>&1 | tee evidence/TD06/baseline-run.txt
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
set -a; . scripts/course-env.sh; . ./release.env; set +a
. scripts/lib-deploy.sh
mkdir -p evidence/TD06

api_id="$(docker compose -p docker-delivery ps -q delivery-api)"
if [ -z "$api_id" ]; then echo "BLOCKED: the API is not running"; exit 1; fi
previous_image="$(docker inspect --format '{{.Config.Image}}' "$api_id")"
if ! is_immutable_ref "$previous_image"; then
  echo "BLOCKED: P is not a lowercase GHCR digest: $previous_image"
  exit 1
fi
printf 'captured_at_utc=%s\nprevious_image=%s\n' "$(date -u +%FT%TZ)" "$previous_image" > evidence/TD06/previous-release.txt
cat evidence/TD06/previous-release.txt

bash scripts/smoke.sh | tee evidence/TD06/before-smoke.txt
bash scripts/regression.sh | tee evidence/TD06/before-regression.txt

for f in scripts/lib-deploy.sh scripts/deploy.sh scripts/rollback.sh; do
  bash -n "$f"
  echo "syntax OK: $f"
done

# --- identity state of P (information, not a failure here) ---
label="$(image_revision "$previous_image")"
reported="$(curl --fail --silent --max-time 5 http://127.0.0.1:8080/version | python3 -c 'import json, sys; print(json.load(sys.stdin).get("git_sha", ""))' || true)"
{
  echo "P label revision : [$label]"
  echo "P /version sha   : [$reported]"
  if is_full_sha "$label" && [ "$label" = "$reported" ]; then
    echo "IDENTITY: OK (the image exposes its revision)"
  else
    echo "IDENTITY: NOT SATISFIED - deploy.sh and rollback.sh will fail identity checks until the image reports its own revision"
  fi
} | tee evidence/TD06/identity-state-of-P.txt

# --- the validator: what is accepted and what is rejected ---
hexa="$(printf 'a%.0s' $(seq 1 64))"
repo="${previous_image%@*}"
{
  echo "== must be accepted =="
  for ref in "$previous_image" "${repo}@sha256:${hexa}"; do
    if is_immutable_ref "$ref"; then echo "accepted: $ref"; else echo "UNEXPECTED REJECTION: $ref"; exit 1; fi
  done
  echo "== must be rejected =="
  for ref in "delivery-api:mutable-tag" "${repo}:latest" "${repo}" "${repo}:v1@sha256:${hexa}" \
             "ghcr.io/GGekGek/docker-devops/delivery-api@sha256:${hexa}" \
             "docker.io/library/nginx@sha256:${hexa}" "${repo}@sha256:abc123" \
             "${repo}@sha256:${hexa^^}" "${repo}@sha256:${hexa} " ""; do
    if is_immutable_ref "$ref"; then echo "UNEXPECTED ACCEPTANCE: [$ref]"; exit 1; else echo "rejected: [$ref]"; fi
  done
} | tee evidence/TD06/ref-validation.txt

# --- script-level rejections, none of which may change anything ---
expect_nonzero() {   # usage: expect_nonzero <output file> <command...>
  local out="$1"; shift
  set +e
  "$@" > "$out" 2>&1
  local st=$?
  set -e
  printf 'exit_code=%s\n' "$st" >> "$out"
  cat "$out"
  test "$st" -ne 0
}
expect_nonzero evidence/TD06/mutable-rejected.txt bash scripts/deploy.sh delivery-api:mutable-tag
expect_nonzero evidence/TD06/no-argument-rejected.txt bash scripts/deploy.sh
expect_nonzero evidence/TD06/two-arguments-rejected.txt bash scripts/deploy.sh "$previous_image" "$previous_image"
tmp_state="$(mktemp -d)"
DEPLOY_STATE_DIR="$tmp_state" expect_nonzero evidence/TD06/rollback-without-state.txt bash scripts/rollback.sh
rm -rf "$tmp_state"

after_image="$(docker inspect --format '{{.Config.Image}}' "$(docker compose -p docker-delivery ps -q delivery-api)")"
{
  echo "before=$previous_image"
  echo "after =$after_image"
} | tee evidence/TD06/image-after-rejection.txt
test "$after_image" = "$previous_image"
if [ -f deploy-state/pending.env ]; then echo "UNEXPECTED: a rejection left a pending marker"; exit 1; fi
echo "BASELINE OK: P recorded, baseline passes, invalid inputs rejected, running image unchanged"
