#!/usr/bin/env bash
# Run: bash scripts/td06-final-check.sh 2>&1 | tee evidence/TD06/final-check.txt
# Checks what can be verified on the active image. Gates that were never run are reported as
# BLOCKED and no missing evidence file is created.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
set -a; . scripts/course-env.sh; set +a
OUT=evidence/TD06
PASS=0; FAIL=0; BLOCKED=0
ok()  { echo "PASS   : $1"; PASS=$((PASS + 1)); }
bad() { echo "FAIL   : $1"; FAIL=$((FAIL + 1)); }
blk() { echo "BLOCKED: $1"; BLOCKED=$((BLOCKED + 1)); }

previous_image="$(sed -n 's/^previous_image=//p' "$OUT/previous-release.txt" 2>/dev/null)"
api_id="$(docker ps -q --filter label=com.docker.compose.project=docker-delivery --filter label=com.docker.compose.service=delivery-api | head -n 1)"
active_image=""
if [ -n "$api_id" ]; then active_image="$(docker inspect --format '{{.Config.Image}}' "$api_id")"; fi

echo "== A. the active image is P =="
if [ -n "$previous_image" ] && [ "$active_image" = "$previous_image" ]; then
  ok "the running API image equals P: $active_image"
else
  bad "the running image [$active_image] differs from P [$previous_image]"
fi
if [ -f deploy-state/release-state.env ]; then
  cur="$(sed -n 's/^current=//p' deploy-state/release-state.env)"
  if [ "$cur" = "$active_image" ]; then ok "deploy-state records the active image"; else bad "deploy-state records [$cur]"; fi
else
  echo "NOTE   : no deploy-state/release-state.env (no real deployment ran)"
fi

echo "== B. behaviour of the active image =="
export DELIVERY_API_IMAGE="$active_image"
label_sha="$(docker image inspect --format '{{index .Config.Labels "org.opencontainers.image.revision"}}' "$active_image" 2>/dev/null)"
echo "NOTE   : OCI revision label of the active image: [$label_sha]"
if EXPECTED_GIT_SHA="$label_sha" bash scripts/smoke.sh > "$OUT/final-smoke.txt" 2>&1; then
  ok "smoke (with EXPECTED_GIT_SHA)"
else
  bad "smoke with EXPECTED_GIT_SHA failed (final-smoke.txt)"
  if bash scripts/smoke.sh > "$OUT/final-smoke-plain.txt" 2>&1; then echo "NOTE   : plain smoke passes, so the failure is identity-related"; else echo "NOTE   : plain smoke fails too"; fi
fi
if EXPECTED_GIT_SHA="$label_sha" bash scripts/regression.sh > "$OUT/final-regression.txt" 2>&1; then ok "persistence regression"; else bad "regression failed (final-regression.txt)"; fi
if bash scripts/verify_runtime_contract.sh > "$OUT/final-runtime-contract.txt" 2>&1; then ok "runtime contract"; else bad "runtime contract violated (final-runtime-contract.txt)"; fi

echo "== C. the first candidate artifact =="
if [ -f "$OUT/first-candidate/ci-artifact/artifacts.sha256" ]; then
  if (cd "$OUT/first-candidate/ci-artifact" && sha256sum --check artifacts.sha256 >/dev/null 2>&1); then ok "candidate artifact checksums"; else bad "candidate artifact checksums"; fi
else
  blk "no candidate artifact to verify"
fi

echo "== D. gates that were never run =="
if grep -Fx 'decision=APPROVED' "$OUT/APPROVAL.md" >/dev/null 2>&1; then ok "decision=APPROVED"; else blk "no decision=APPROVED ($(head -n 1 "$OUT/APPROVAL.md" 2>/dev/null))"; fi
concl="$(python3 -c "import json,sys; print(json.load(open(sys.argv[1])).get('conclusion',''))" "$OUT/first-candidate/ci-run.json" 2>/dev/null)"
if [ "$concl" = success ]; then ok "CI run succeeded"; else blk "the candidate CI run concluded [$concl], not success"; fi
if [ -s "$OUT/regression-before-rollback.txt" ] && grep -Eq '^exit_code=[1-9][0-9]*$' "$OUT/regression-before-rollback.txt"; then ok "regression failed while D was active"; else blk "no failing regression with D active"; fi
if [ -s "$OUT/after-regression.txt" ]; then ok "regression with D active recorded"; else blk "no regression run with D active"; fi
if [ -s "$OUT/regression-after-rollback.txt" ]; then ok "regression after rollback recorded"; else blk "no regression after rollback"; fi

echo "== Summary: $PASS passed, $FAIL failed, $BLOCKED blocked =="
if [ "$FAIL" -gt 0 ]; then echo "RESULT: FAILED checks need diagnosis"; exit 1; fi
if [ "$BLOCKED" -gt 0 ]; then echo "RESULT: BLOCKED gates were not run; the verifiable checks above passed"; exit 2; fi
echo "RESULT: ALL CHECKS PASSED"