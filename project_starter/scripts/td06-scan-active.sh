#!/usr/bin/env bash
# Run: bash scripts/td06-scan-active.sh 2>&1 | tee evidence/FINAL/scan-active-run.txt
# Scans the digest that is ACTIVE right now (read from the running container, never from a saved file).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
set -a; . scripts/course-env.sh; set +a
. scripts/lib-deploy.sh
: "${TRIVY_IMAGE:?TRIVY_IMAGE is missing from course-env.sh}"
: "${COURSE_IMAGE_PLATFORM:?COURSE_IMAGE_PLATFORM is missing from course-env.sh}"
OUT=evidence/FINAL/scan-active
mkdir -p "$OUT"

api_id="$(service_id delivery-api)"
[ -n "$api_id" ] || { echo "STOP: the API is not running"; exit 1; }
active="$(docker inspect --format '{{.Config.Image}}' "$api_id")"
is_immutable_ref "$active" || { echo "STOP: the active image is not an immutable GHCR digest: $active"; exit 1; }
want_id="$(docker image inspect "$active" --format '{{.Id}}')"
got_id="$(docker inspect --format '{{.Image}}' "$api_id")"
[ "$want_id" = "$got_id" ] || { echo "STOP: the container image id differs from the local image of $active"; exit 1; }
echo "active digest: $active"

scan_dir="$(mktemp -d)"
trap 'rm -f -- "$scan_dir/api.tar"; rmdir -- "$scan_dir"' EXIT
started="$(date -u +%FT%TZ)"
docker image save --output "$scan_dir/api.tar" "$active"
test -s "$scan_dir/api.tar"
docker run --rm --platform "$COURSE_IMAGE_PLATFORM" "$TRIVY_IMAGE" version > "$OUT/trivy-version.txt" 2>&1 || true

run_trivy() {   # usage: run_trivy <stdout file> <stderr file> <trivy options>
  local o="$1" e="$2"
  shift 2
  if ! docker run --rm --platform "$COURSE_IMAGE_PLATFORM" \
      --mount "type=bind,source=$scan_dir,target=/scan,readonly" \
      "$TRIVY_IMAGE" image --input /scan/api.tar "$@" > "$o" 2> "$e"; then
    echo "STOP: Trivy failed; its stderr is kept in $e" >&2
    tail -n 15 "$e" >&2
    exit 1
  fi
}
run_trivy "$OUT/sbom.cdx.json" "$OUT/trivy-sbom.stderr.txt" --format cyclonedx
run_trivy "$OUT/vulnerabilities.json" "$OUT/trivy-vuln.stderr.txt" --scanners vuln --format json
python3 -m json.tool "$OUT/sbom.cdx.json" > /dev/null
python3 -m json.tool "$OUT/vulnerabilities.json" > /dev/null

printf '%s\n' "$active" > "$OUT/scanned-digest.txt"
{
  echo "scan_started_utc=$started"
  echo "scanner_image=$TRIVY_IMAGE"
  echo "image_id=$want_id"
  echo "tar_sha256=$(sha256sum "$scan_dir/api.tar" | cut -d' ' -f1)"
} > "$OUT/scan-run.txt"
(cd "$OUT" && sha256sum sbom.cdx.json vulnerabilities.json scanned-digest.txt > scanner-artifacts.sha256 && sha256sum --check scanner-artifacts.sha256)

now="$(docker inspect --format '{{.Config.Image}}' "$(service_id delivery-api)")"
[ "$now" = "$active" ] || { echo "STOP: the active image changed during the scan"; exit 1; }

python3 - "$OUT" <<'PY' | tee "$OUT/scan-summary.txt"
import collections
import json
import sys

d = sys.argv[1]
sbom = json.load(open(d + "/sbom.cdx.json"))
vul = json.load(open(d + "/vulnerabilities.json"))
sev = collections.Counter()
fixable = 0
for r in vul.get("Results") or []:
    for v in r.get("Vulnerabilities") or []:
        sev[v.get("Severity", "UNKNOWN")] += 1
        if v.get("Severity") in ("CRITICAL", "HIGH") and v.get("FixedVersion"):
            fixable += 1
print("SBOM bomFormat:", sbom.get("bomFormat"), "| components:", len(sbom.get("components") or []))
print("unfiltered findings by severity:", dict(sev))
print("CRITICAL or HIGH findings with a fix available:", fixable)
print("(facts about the active image, not a release decision)")
PY
echo "scan of the active digest complete: $OUT"