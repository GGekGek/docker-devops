#!/usr/bin/env bash
# Writes evidence/TD06/OBSERVATIONS.md from files that exist. Values are read, never invented;
# anything missing is written as "not available". Unexecuted gates are marked BLOCKED.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
OUT=evidence/TD06
FC="$OUT/first-candidate"

val() { sed -n "s/^$2=//p" "$1" 2>/dev/null | head -n 1; }
na() { if [ -n "${1:-}" ]; then printf '%s' "$1"; else printf 'not available'; fi; }
jfield() { python3 -c "import json,sys; print(json.load(open(sys.argv[1])).get(sys.argv[2], ''))" "$1" "$2" 2>/dev/null; }

now="$(date -u +%FT%TZ)"
docker_ver="$(docker version --format 'client {{.Client.Version}}, server {{.Server.Version}}' 2>/dev/null)"
head_sha="$(git rev-parse HEAD)"
release_sha="$(val "$OUT/release-source.txt" release_sha)"
run_url="$(jfield "$FC/ci-run.json" url)"
run_concl="$(jfield "$FC/ci-run.json" conclusion)"
run_head="$(jfield "$FC/ci-run.json" headSha)"
D="$(val "$FC/ci-artifact/release-source.txt" image)"
D_sha="$(val "$FC/ci-artifact/release-source.txt" release_sha)"
gate="$(cat "$FC/ci-artifact/gate-result.txt" 2>/dev/null)"
P="$(val "$OUT/previous-release.txt" previous_image)"

api_id="$(docker ps -q --filter label=com.docker.compose.project=docker-delivery --filter label=com.docker.compose.service=delivery-api | head -n 1)"
active=""
if [ -n "$api_id" ]; then active="$(docker inspect --format '{{.Config.Image}}' "$api_id" 2>/dev/null)"; fi

same_sha="no or not available"
if [ -n "$release_sha" ] && [ "$run_head" = "$release_sha" ]; then same_sha="yes"; fi
unchanged="no or not available"
if [ -n "$P" ] && [ "$active" = "$P" ]; then unchanged="yes"; fi

base="not confirmed (no BASELINE OK in baseline-run.txt)"
if grep -q 'BASELINE OK' "$OUT/baseline-run.txt" 2>/dev/null; then
  base="completed (the baseline script runs under errexit and pipefail and reached BASELINE OK)"
fi

sums="$(grep -E 'sbom.cdx.json|vulnerabilities.json' "$FC/ci-artifact/artifacts.sha256" 2>/dev/null)"
sumcheck="not available"
if [ -f "$FC/ci-artifact/artifacts.sha256" ]; then
  if (cd "$FC/ci-artifact" && sha256sum --check artifacts.sha256 >/dev/null 2>&1); then sumcheck="OK"; else sumcheck="FAILED"; fi
fi

approval="$(head -n 1 "$OUT/APPROVAL.md" 2>/dev/null)"
jobs="$(grep -E '^(job|   step)' "$OUT/audit-run.txt" 2>/dev/null)"
gate_find="$(grep -E '^(gate findings|unfiltered inventory)' "$FC/gate-summary.txt" 2>/dev/null)"
neg="$(grep -c '^PASS: rejected' "$OUT/policy-negative.txt" 2>/dev/null)"
ident="$(tail -n 1 "$OUT/identity-state-of-P.txt" 2>/dev/null)"

triage="not available"
if [ -f "$OUT/TRIAGE.md" ]; then triage="present, $(grep -c '<<' "$OUT/TRIAGE.md") placeholder(s) left"; fi

verified=""
add() { verified="$verified- $1"$'\n'; }
if printf '%s' "$jobs" | grep -q 'validate source and delivery definitions -> success'; then add "The CI validate job succeeded (audit-run.txt)."; fi
if printf '%s' "$jobs" | grep -q 'Enforce the release gate -> failure'; then add "The CI publish job failed at the release gate step (audit-run.txt)."; fi
if grep -q 'BASELINE OK' "$OUT/baseline-run.txt" 2>/dev/null; then add "The deployment scripts rejected a mutable tag, a missing argument, two arguments and a rollback without recorded state, and the running image was unchanged (baseline-run.txt, mutable-rejected.txt, ref-validation.txt)."; fi
if [ -n "$neg" ] && [ "$neg" != "0" ]; then add "The delivery policy validator rejected $neg deliberately violated definitions (policy-negative.txt)."; fi
if printf '%s' "$gate" | grep -q 'gate_exit_code=1'; then add "The release gate returned exit code 1 for the candidate: fixed CRITICAL or HIGH findings exist (gate-summary.txt)."; fi
if [ -z "$verified" ]; then verified="- nothing could be confirmed from the evidence files"$'\n'; fi

cat > "$OUT/OBSERVATIONS.md" <<MD
# TD06 Observations

Generated from files under evidence/TD06. Values are read from those files. BLOCKED means the gate was not executed.

## Environment
- UTC time of this write-up: $now
- Docker: $(na "$docker_ver")
- Evidence commit (HEAD): $head_sha. The release SHA below is the commit the candidate was built from; they can differ.

## Source, CI run and candidate
- Release SHA recorded: $(na "$release_sha")
- CI run: $(na "$run_url"), conclusion: $(na "$run_concl"), head sha equals the release SHA: $same_sha
- Job results:
$(printf '%s\n' "$jobs" | sed 's/^/    /')
- Candidate D (the only candidate built): $(na "$D") ; source SHA in its artifact: $(na "$D_sha")
- Previous release P: $(na "$P")

## Scan and SBOM
- Artifact checksums (candidate D): $sumcheck
$(printf '%s\n' "$sums" | sed 's/^/    /')
- Release gate result: $(na "$gate")
$(printf '%s\n' "$gate_find" | sed 's/^/    /')
- Triage file: $triage
- The gate output is filtered to fixed CRITICAL and HIGH findings; the unfiltered inventory is the full list. HIGH findings without a fix are outside the gate by policy and stay in the inventory.

## Review and approval
- Reviewer decision: $(na "$approval")

## Deployment, regression and rollback
- BLOCKED (not executed): registry login on the Docker host, scripts/deploy.sh for a candidate, smoke and regression with D active, the regression failure demonstration, scripts/rollback.sh, and the regression after rollback.
- Reason: no approved candidate. D was rejected by the automated gate, and no authorized reviewer other than the deployer was available.
- Rollback trigger: BLOCKED (no deployment happened).
- Active image before the exercise (P): $(na "$P")
- Active image now: $(na "$active") ; unchanged: $unchanged
- Baseline smoke and regression on P, before any candidate: $base (outputs: before-smoke.txt, before-regression.txt)

## What was verified
$verified
## Remaining limitations
- scripts/deploy.sh ran once for real, to deploy the locally built rebuild that is now P (evidence/TD06/p2-deploy.txt, deploy-state/history.log). It never deployed a CI-built approved candidate. scripts/rollback.sh never ran, so the failing-then-passing regression demonstration and the rollback itself are not evidenced here.
- P is that locally built rebuild, which exposes its revision. It was established by the deployer alone, without reviewer approval. The TD5 scan and SBOM describe the previous image (b727f306...); the scan of the active digest is in evidence/FINAL/scan-active.
- Their state layout (deploy-state/release-state.env, no --initialize option) differs from the course runbook text (deploy/state/..., --initialize); they need adapting before a real deployment.
- Identity of P (OCI revision against /version): $(na "$ident")
- Application image rollback does not restore PostgreSQL data; no database restore was performed.
- Anyone who can use the Docker engine on this host controls every container and volume, whatever the container hardening.
MD
echo "wrote $OUT/OBSERVATIONS.md"