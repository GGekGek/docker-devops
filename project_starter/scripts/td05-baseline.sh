#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

set -a
. scripts/course-env.sh
. ./release.env
set +a

case "$DELIVERY_API_IMAGE" in
  ghcr.io/*@sha256:*) ;;
  *) echo "BLOCKED: exact GHCR digest required"; exit 1 ;;
esac

OUT=evidence/TD05
mkdir -p "$OUT"
printf 'captured_at_utc=%s\nimage=%s\n' "$(date -u +%FT%TZ)" "$DELIVERY_API_IMAGE" > "$OUT/image-under-review.txt"

docker compose -p docker-delivery ps | tee "$OUT/before-ps.txt"
bash scripts/smoke.sh | tee "$OUT/before-smoke.txt"
bash scripts/regression.sh | tee "$OUT/before-regression.txt"

# Verify: the coordinate under review is the one actually running.
api_cid="$(docker compose -p docker-delivery ps -q delivery-api)"
running_ref="$(docker inspect "$api_cid" --format '{{.Config.Image}}')"
running_id="$(docker inspect "$api_cid" --format '{{.Image}}')"
local_id="$(docker image inspect "$DELIVERY_API_IMAGE" --format '{{.Id}}')"
{
  echo "release.env image : $DELIVERY_API_IMAGE"
  echo "running container : $running_ref"
  echo "running image id  : $running_id"
  echo "local image id    : $local_id"
} | tee "$OUT/image-match.txt"
if [ "$running_ref" != "$DELIVERY_API_IMAGE" ] || [ "$running_id" != "$local_id" ]; then
  echo "STOP: the image under review differs from the running container; do not scan." | tee -a "$OUT/image-match.txt"
  exit 1
fi
echo "MATCH: baseline passed, image under review equals the running container" | tee -a "$OUT/image-match.txt"
