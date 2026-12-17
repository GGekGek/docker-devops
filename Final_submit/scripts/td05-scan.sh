#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

set -a
. scripts/course-env.sh
. ./release.env
set +a
: "${TRIVY_IMAGE:?TRIVY_IMAGE is missing from course-env.sh}"
: "${COURSE_IMAGE_PLATFORM:?COURSE_IMAGE_PLATFORM is missing from course-env.sh}"

OUT=evidence/TD05

# --- Gate: the image to scan must be the Step 1 image and the running one ---
reviewed="$(sed -n 's/^image=//p' "$OUT/image-under-review.txt")"
[ "$reviewed" = "$DELIVERY_API_IMAGE" ] || { echo "STOP: release.env changed since Step 1; rerun the baseline" >&2; exit 1; }
grep -q '^MATCH:' "$OUT/image-match.txt" || { echo "STOP: Step 1 did not confirm the running image; do not scan" >&2; exit 1; }
api_cid="$(docker compose -p docker-delivery ps -q delivery-api)"
[ "$(docker inspect "$api_cid" --format '{{.Config.Image}}')" = "$DELIVERY_API_IMAGE" ] || { echo "STOP: the running container does not use the image under review" >&2; exit 1; }

# --- Export the image to a tar (the only thing the scanner receives) ---
scan_dir="$(mktemp -d)"
trap 'rm -f -- "$scan_dir/api.tar"; rmdir -- "$scan_dir"' EXIT
scan_started="$(date -u +%FT%TZ)"
docker image save --output "$scan_dir/api.tar" "$DELIVERY_API_IMAGE"
test -s "$scan_dir/api.tar"
(cd "$scan_dir" && sha256sum api.tar) > "$OUT/exported-tar.sha256"

docker run --rm --platform "$COURSE_IMAGE_PLATFORM" "$TRIVY_IMAGE" version > "$OUT/trivy-version.txt" 2>&1 || true
{
  echo "scanner_image=$TRIVY_IMAGE"
  echo "scan_started_utc=$scan_started"
} > "$OUT/scan-run.txt"

run_trivy() {   # usage: run_trivy <stdout file> <stderr file> <trivy options>
  local o="$1" e="$2"
  shift 2
  if ! docker run --rm --platform "$COURSE_IMAGE_PLATFORM" \
      --mount "type=bind,source=$scan_dir,target=/scan,readonly" \
      "$TRIVY_IMAGE" image --input /scan/api.tar "$@" > "$o" 2> "$e"; then
    echo "STOP: Trivy failed. Its stderr is kept in $e (look for offline or database update errors)." >&2
    tail -n 15 "$e" >&2
    exit 1
  fi
}
run_trivy "$OUT/sbom.cdx.json" "$OUT/trivy-sbom.stderr.txt" --format cyclonedx
run_trivy "$OUT/vulnerabilities.json" "$OUT/trivy-vuln.stderr.txt" --scanners vuln --format json

# --- Verify ---
test -s "$OUT/sbom.cdx.json"
test -s "$OUT/vulnerabilities.json"
python3 -m json.tool "$OUT/sbom.cdx.json" >/dev/null
python3 -m json.tool "$OUT/vulnerabilities.json" >/dev/null
printf '%s\n' "$DELIVERY_API_IMAGE" > "$OUT/scanned-digest.txt"
[ "$(cat "$OUT/scanned-digest.txt")" = "$reviewed" ] || { echo "STOP: scanned digest differs from Step 1" >&2; exit 1; }
sha256sum "$OUT/sbom.cdx.json" "$OUT/vulnerabilities.json" > "$OUT/scanner-artifacts.sha256"
sha256sum -c "$OUT/scanner-artifacts.sha256"

rm -f -- "$scan_dir/api.tar"
rmdir -- "$scan_dir"
trap - EXIT

# --- Record what was observed (nothing here is prewritten) ---
{
  echo "scan_started_utc    : $scan_started"
  echo "scanner image       : $TRIVY_IMAGE"
  echo "image under review  : $DELIVERY_API_IMAGE"
  echo "docker image id     : $(docker image inspect "$DELIVERY_API_IMAGE" --format '{{.Id}}')"
  echo "exported tar sha256 : $(cut -d' ' -f1 "$OUT/exported-tar.sha256")"
  cat "$OUT/trivy-version.txt"
  python3 - "$OUT" <<'PY'
import collections
import json
import sys

out = sys.argv[1]
sbom = json.load(open(out + "/sbom.cdx.json"))
vul = json.load(open(out + "/vulnerabilities.json"))

comps = sbom.get("components")
print("SBOM bomFormat      :", sbom.get("bomFormat"))
print("SBOM specVersion    :", sbom.get("specVersion"))
print("SBOM components     :", len(comps) if isinstance(comps, list) else "NO components array")
print("SBOM component types:", dict(collections.Counter(c.get("type") for c in (comps or []))))
mc = (sbom.get("metadata") or {}).get("component") or {}
print("SBOM subject        :", mc.get("type"), mc.get("name"))
for p in mc.get("properties") or []:
    n = p.get("name", "")
    if "ImageID" in n or "RepoDigest" in n or "RepoTag" in n:
        print("SBOM property       :", n, "=", p.get("value"))

meta = vul.get("Metadata") or {}
print("Scan artifact       :", vul.get("ArtifactName"), vul.get("ArtifactType"))
print("Scan image id       :", meta.get("ImageID"))
print("Scan OS             :", meta.get("OS"))
results = vul.get("Results") or []
print("Scan result targets :", [(r.get("Target"), r.get("Class")) for r in results])
sev = collections.Counter()
total = 0
fixed = 0
for r in results:
    for v in r.get("Vulnerabilities") or []:
        total += 1
        sev[v.get("Severity", "UNKNOWN")] += 1
        if v.get("FixedVersion"):
            fixed += 1
print("Vulnerabilities     :", total, dict(sev), "| with a fix available:", fixed)
PY
  echo "== database and update lines in Trivy stderr =="
  grep -i -h -E 'db|database|vulnerab|download|update|offline|error|fatal|warn' \
    "$OUT/trivy-sbom.stderr.txt" "$OUT/trivy-vuln.stderr.txt" || echo "(no matching lines)"
} | tee "$OUT/scan-summary.txt"
