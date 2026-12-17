#!/usr/bin/env bash
# Run: bash scripts/td06-final-pack.sh 2>&1 | tee evidence/FINAL/final-pack-run.txt
# Puts the SBOM of the ACTIVE digest in the final pack and records integrated smoke and regression.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
set -a; . scripts/course-env.sh; set +a
OUT=evidence/FINAL
mkdir -p "$OUT" final-docker-delivery-pack/security

api_id="$(docker ps -q --filter label=com.docker.compose.project=docker-delivery --filter label=com.docker.compose.service=delivery-api | head -n 1)"
active_image=""
if [ -n "$api_id" ]; then active_image="$(docker inspect --format '{{.Config.Image}}' "$api_id")"; fi
scanned_image="$(cat evidence/FINAL/scan-active/scanned-digest.txt 2>/dev/null)"
if [ -z "$active_image" ] || [ "$active_image" != "$scanned_image" ]; then
  echo "STOP: the active image [$active_image] differs from the digest the TD5 SBOM describes [$scanned_image]. Scan the active digest first."
  exit 1
fi

install -m 0644 evidence/FINAL/scan-active/sbom.cdx.json final-docker-delivery-pack/security/sbom.cdx.json
python3 -m json.tool final-docker-delivery-pack/security/sbom.cdx.json > /dev/null || { echo "STOP: the SBOM is not valid JSON"; exit 1; }

export DELIVERY_API_IMAGE="$active_image"
bash scripts/smoke.sh 2>&1 | tee "$OUT/integrated-smoke.txt"
smoke_status=${PIPESTATUS[0]}
bash scripts/regression.sh 2>&1 | tee "$OUT/integrated-regression.txt"
reg_status=${PIPESTATUS[0]}
now_image="$(docker inspect --format '{{.Config.Image}}' "$(docker ps -q --filter label=com.docker.compose.project=docker-delivery --filter label=com.docker.compose.service=delivery-api | head -n 1)")"
unchanged="no"
if [ "$now_image" = "$active_image" ]; then unchanged="yes"; fi
label="$(docker image inspect --format '{{index .Config.Labels "org.opencontainers.image.revision"}}' "$active_image" 2>/dev/null)"
ident="$(tail -n 1 evidence/TD06/identity-state-of-P.txt 2>/dev/null)"

cat > "$OUT/OBSERVATIONS.md" <<MD
# Final observations

Facts read at the time of writing. Review this file before keeping it.

- UTC time: $(date -u +%FT%TZ)
- Docker: $(docker version --format 'client {{.Client.Version}}, server {{.Server.Version}}' 2>/dev/null)
- Active digest: $active_image
- OCI revision label of the active image: ${label:-not available}
- SBOM in the pack: the SBOM generated for this active digest (evidence/FINAL/scan-active), sha256 $(sha256sum final-docker-delivery-pack/security/sbom.cdx.json | cut -d' ' -f1)
- Definition commit (HEAD): $(git rev-parse HEAD). It can be newer than the source revision of the active image.
- Integrated smoke exit code: $smoke_status; integrated regression exit code: $reg_status
- Active image unchanged by these tests: $unchanged
- Recovery status: the deployment, rollback and regression-after-rollback gates were BLOCKED (no approved candidate; see evidence/TD06/APPROVAL.md and deploy-BLOCKED.md). The runtime was never rolled back.
- Remaining limitation: deploy.sh deployed this image once, from a local build, without reviewer approval; rollback.sh never ran and no CI-built candidate was deployed. Identity of the active image: ${ident:-not available}
MD
echo "wrote $OUT/OBSERVATIONS.md"