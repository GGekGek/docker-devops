#!/usr/bin/env bash
# Negative test: the verifier must REJECT a deliberately violating throwaway project.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
set -a; . scripts/course-env.sh; set +a
OUT=evidence/TD05
tmp="$(mktemp -d)"
cat > "$tmp/compose.yaml" <<'YAML'
name: td05-negative
x-labels: &labels
  course.lab: TD05
  course.environment: course-lab
services:
  proxy:
    image: "${PYTHON_IMAGE}"
    command: ["sleep", "300"]
    labels: *labels
  delivery-api:
    image: "${PYTHON_IMAGE}"
    command: ["sleep", "300"]
    labels: *labels
    ports:
      - "127.0.0.1:18081:8000"
    environment:
      POSTGRES_PASSWORD: unused-negative-test
  postgres:
    image: "${PYTHON_IMAGE}"
    command: ["sleep", "300"]
    labels: *labels
YAML
cleanup() {
  docker compose -p td05-negative -f "$tmp/compose.yaml" down --remove-orphans >/dev/null 2>&1 || true
  rm -rf "$tmp"
}
trap cleanup EXIT
docker compose -p td05-negative -f "$tmp/compose.yaml" up --detach --no-build
sleep 2
CONTRACT_PROJECT=td05-negative bash scripts/verify_runtime_contract.sh > "$OUT/runtime-contract-negative.txt" 2>&1
st=$?
printf 'exit_code=%s\n' "$st" >> "$OUT/runtime-contract-negative.txt"
grep -E '^(VIOLATION|RUNTIME|exit_code)' "$OUT/runtime-contract-negative.txt" | head -n 40
if [ "$st" -ne 0 ]; then
  echo "PASS: the verifier rejected the violating project (exit $st)"
else
  echo "FAIL: the verifier accepted a violating project"
  exit 1
fi
