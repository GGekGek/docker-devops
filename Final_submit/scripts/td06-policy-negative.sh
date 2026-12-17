#!/usr/bin/env bash
# Run: bash scripts/td06-policy-negative.sh 2>&1 | tee evidence/TD06/policy-negative.txt
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
set -a; . scripts/course-env.sh; set +a
root="$(git rev-parse --show-toplevel)"
wf="$root/.github/workflows/container-delivery.yml"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
FAILS=0
export DELIVERY_API_IMAGE="ghcr.io/example/example/delivery-api@sha256:$(printf '0%.0s' $(seq 1 64))"
docker compose -p docker-delivery config --format json > "$tmp/compose.json"

echo "== the unmodified definitions must be accepted =="
for pair in "workflow $wf" "compose $tmp/compose.json" "dockerfile Dockerfile"; do
  # shellcheck disable=SC2086
  if python3 scripts/validate_delivery_policy.py $pair; then :; else echo "FAIL: a real definition was rejected"; FAILS=$((FAILS + 1)); fi
done

python3 - "$wf" "$tmp/compose.json" Dockerfile "$tmp" > "$tmp/manifest.txt" <<'PY'
import json
import pathlib
import re
import sys

wf_path, compose_path, dockerfile_path, out = sys.argv[1:5]
out = pathlib.Path(out)
wf = open(wf_path, encoding="utf-8").read()
comp = json.load(open(compose_path, encoding="utf-8"))
df = open(dockerfile_path, encoding="utf-8").read()
cases = []


def add(kind, name, new, old, expect, suffix):
    assert new != old, f"mutation {name} changed nothing"
    p = out / f"{kind}-{name}{suffix}"
    p.write_text(new if isinstance(new, str) else json.dumps(new), encoding="utf-8")
    cases.append(f"{kind}|{p}|{expect}")


def wf_case(name, fn, expect):
    add("workflow", name, fn(wf), wf, expect, ".yml")


def df_case(name, fn, expect):
    add("dockerfile", name, fn(df), df, expect, ".txt")


def comp_case(name, fn, expect):
    c = json.loads(json.dumps(comp))
    fn(c)
    add("compose", name, c, comp, expect, ".json")


wf_case("unpinned-action", lambda t: re.sub(r"(uses:\s*actions/checkout)@[0-9a-f]{40}", r"\1@v4", t, count=1), "not pinned")
wf_case("pull-request-target", lambda t: t.replace("  pull_request:", "  pull_request_target:", 1), "pull_request_target")
wf_case("workflow-packages-write", lambda t: re.sub(r"^permissions:\n  contents: read\n", "permissions:\n  contents: read\n  packages: write\n", t, count=1, flags=re.M), "too broad")
wf_case("validate-job-publishes", lambda t: t.replace("    runs-on: ubuntu-24.04\n", "    runs-on: ubuntu-24.04\n    permissions:\n      contents: read\n      packages: write\n", 1), "only the publish job")
wf_case("deployment-secret", lambda t: t.replace("    timeout-minutes: 20\n", "    timeout-minutes: 20\n    env:\n      DEPLOY_KEY: ${{ secrets.VPS_DEPLOY_KEY }}\n", 1), "VPS_DEPLOY_KEY")
wf_case("checkout-keeps-token", lambda t: t.replace("persist-credentials: false", "persist-credentials: true", 1), "persist-credentials")
wf_case("publish-on-pull-request", lambda t: re.sub(r"^    if: github\.event_name == 'push'.*\n", "", t, count=1, flags=re.M), "restricted to push")
comp_case("api-publishes-port", lambda c: c["services"]["delivery-api"].__setitem__("ports", [{"mode": "ingress", "target": 8000, "published": "8000", "protocol": "tcp"}]), "host publication")
comp_case("proxy-not-loopback", lambda c: c["services"]["proxy"]["ports"][0].__setitem__("host_ip", "0.0.0.0"), "host publication")
comp_case("password-in-environment", lambda c: c["services"]["postgres"]["environment"].__setitem__("POSTGRES_PASSWORD", "x"), "POSTGRES_PASSWORD")
comp_case("no-cap-drop", lambda c: c["services"]["proxy"].pop("cap_drop", None), "capabilities")
comp_case("writable-api-root", lambda c: c["services"]["delivery-api"].__setitem__("read_only", False), "read-only root")
comp_case("no-memory-limit", lambda c: c["services"]["postgres"].pop("mem_limit", None), "mem_limit")
df_case("no-env-revision", lambda t: re.sub(r"^ENV APP_VERSION=.*GIT_SHA=.*\n", "", t, flags=re.M), "GIT_SHA")
df_case("root-user", lambda t: t + "\nUSER root\n", "USER")
print("\n".join(cases))
PY

echo "== each deliberately violated requirement must be rejected =="
while IFS='|' read -r kind file expect; do
  res="$(python3 scripts/validate_delivery_policy.py "$kind" "$file" 2>&1)"
  st=$?
  if [ "$st" -ne 0 ] && printf '%s' "$res" | grep -qF "$expect"; then
    echo "PASS: rejected [$(basename "$file")] -> $(printf '%s' "$res" | grep -m1 VIOLATION)"
  else
    echo "FAIL: not rejected as expected [$(basename "$file")] (exit $st, expected text: $expect)"
    FAILS=$((FAILS + 1))
  fi
done < "$tmp/manifest.txt"
echo "== Summary: $FAILS failed check(s) =="
exit "$FAILS"
