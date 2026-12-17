#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
set -a; . scripts/course-env.sh; . ./release.env; set +a
OUT=evidence/TD05
echo "utc_now=$(date -u +%FT%TZ)"
docker version --format 'docker_client={{.Client.Version}} docker_server={{.Server.Version}}'
echo "compose=$(docker compose version --short)"
echo "rootless_engine=$(docker info --format '{{json .SecurityOptions}}' | grep -q rootless && echo yes || echo no)"
echo "image_under_review=$(sed -n 's/^image=//p' "$OUT/image-under-review.txt")"
echo "release_env_image=$DELIVERY_API_IMAGE"
echo "running_api_image=$(docker inspect "$(docker compose -p docker-delivery ps -q delivery-api)" --format '{{.Config.Image}}')"
echo "== scan =="
cat "$OUT/scan-run.txt" "$OUT/trivy-version.txt"
grep -i -h -E 'db|database|download|update|offline|error|fatal|warn' "$OUT/trivy-sbom.stderr.txt" "$OUT/trivy-vuln.stderr.txt" || echo "(no database line in stderr)"
echo "== artifact hashes =="
cat "$OUT/scanner-artifacts.sha256"
sha256sum -c "$OUT/scanner-artifacts.sha256"
echo "== denied actions (exit codes) =="
grep -H exit_code "$OUT"/*denied*.txt
echo "== summaries =="
tail -n 3 "$OUT/hardening-checks.txt" "$OUT/denial-summary.txt"
