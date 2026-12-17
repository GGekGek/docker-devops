#!/usr/bin/env bash
# Usage: bash scripts/td06-audit-run.sh [release_sha]
# Audits ONE CI run for the release SHA, downloads its exact artifact and prepares a review packet.
# It never edits a downloaded file and it never writes an approval decision.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
. scripts/lib-deploy.sh
OUT=evidence/TD06

release_sha="${1:-$(sed -n 's/^release_sha=//p' "$OUT/release-source.txt")}"
is_full_sha "$release_sha" || { echo "BLOCKED: no full 40-hex release SHA"; exit 1; }
previous_image="$(sed -n 's/^previous_image=//p' "$OUT/previous-release.txt")"
is_immutable_ref "$previous_image" || { echo "BLOCKED: P is missing or not a GHCR digest"; exit 1; }
command -v gh >/dev/null || { echo "BLOCKED: gh is not installed"; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "BLOCKED: gh is not authenticated (run: gh auth login)"; exit 1; }

run_id="$(gh run list --workflow container-delivery.yml --commit "$release_sha" --limit 20 \
  --json databaseId,headSha --jq "[.[] | select(.headSha == \"$release_sha\")][0].databaseId")"
if [ -z "$run_id" ] || [ "$run_id" = "null" ]; then echo "BLOCKED: no workflow run for $release_sha"; exit 1; fi
echo "run id: $run_id"

set +e
gh run watch "$run_id" --exit-status > "$OUT/ci-watch.txt" 2>&1
watch_status=$?
set -e
echo "gh run watch exit code: $watch_status"
gh run view "$run_id" --json url,headSha,event,status,conclusion,jobs > "$OUT/ci-run.json"
python3 - "$release_sha" <<'PY'
import json
import pathlib
import sys

run = json.loads(pathlib.Path("evidence/TD06/ci-run.json").read_text())
print("run url   :", run["url"])
print("head sha  :", run["headSha"])
print("event     :", run["event"], "| status:", run["status"], "| conclusion:", run["conclusion"])
for j in run.get("jobs", []):
    print("job       :", j["name"], "->", j["conclusion"])
    for s in j.get("steps", []):
        if s.get("conclusion") not in ("success", "skipped", None):
            print("   step   :", s["name"], "->", s["conclusion"])
if run.get("headSha") != sys.argv[1] or run.get("conclusion") != "success":
    raise SystemExit("BLOCKED: wrong or unsuccessful CI run")
PY

rm -rf "$OUT/ci"
mkdir -p "$OUT/ci"
gh run download "$run_id" --name "release-evidence-$release_sha" --dir "$OUT/ci"
(cd "$OUT/ci" && sha256sum --check artifacts.sha256)
python3 -m json.tool "$OUT/ci/sbom.cdx.json" >/dev/null
python3 -m json.tool "$OUT/ci/vulnerabilities.json" >/dev/null
python3 -m json.tool "$OUT/ci/gate-critical-high-fixed.json" >/dev/null

candidate_image="$(sed -n 's/^image=//p' "$OUT/ci/release-source.txt")"
artifact_sha="$(sed -n 's/^release_sha=//p' "$OUT/ci/release-source.txt")"
digest_file="$(cat "$OUT/ci/digest.txt")"
is_immutable_ref "$candidate_image" || { echo "BLOCKED: D is not a lowercase GHCR digest"; exit 1; }
[ "$candidate_image" = "$digest_file" ] || { echo "BLOCKED: release-source.txt and digest.txt disagree"; exit 1; }
[ "$artifact_sha" = "$release_sha" ] || { echo "BLOCKED: the artifact SHA differs from the release SHA"; exit 1; }
[ "$candidate_image" != "$previous_image" ] || { echo "BLOCKED: D equals P"; exit 1; }
echo "gate result: $(cat "$OUT/ci/gate-result.txt")"
printf 'candidate=%s\nsource=%s\nrun_id=%s\nrun_url=%s\nprevious=%s\n' \
  "$candidate_image" "$release_sha" "$run_id" "$(python3 -c 'import json; print(json.load(open("evidence/TD06/ci-run.json"))["url"])')" \
  "$previous_image" > "$OUT/candidate.txt"
cat "$OUT/candidate.txt"

python3 - "$OUT" > "$OUT/REVIEW-PACKET.md" <<'PY'
import collections
import json
import sys

out = sys.argv[1]
facts = dict(line.split("=", 1) for line in open(out + "/candidate.txt").read().splitlines() if "=" in line)
run = json.load(open(out + "/ci-run.json"))
vul = json.load(open(out + "/ci/vulnerabilities.json"))
gate = json.load(open(out + "/ci/gate-critical-high-fixed.json"))
sbom = json.load(open(out + "/ci/sbom.cdx.json"))
sev = collections.Counter(v.get("Severity", "UNKNOWN") for r in (vul.get("Results") or []) for v in (r.get("Vulnerabilities") or []))
gate_n = sum(len(r.get("Vulnerabilities") or []) for r in (gate.get("Results") or []))
print("# Review packet: facts only. The decision belongs to the reviewer.\n")
print(f"- Candidate D: `{facts['candidate']}`")
print(f"- Current release P: `{facts['previous']}`")
print(f"- Source SHA: `{facts['source']}`")
print(f"- CI run: {facts['run_url']} (event {run['event']}, conclusion {run['conclusion']})")
for j in run.get("jobs", []):
    print(f"- Job `{j['name']}`: {j['conclusion']}")
print(f"- SBOM format and components: {sbom.get('bomFormat')} {sbom.get('specVersion')}, {len(sbom.get('components') or [])} components")
print(f"- Unfiltered vulnerability inventory by severity: {dict(sev)}")
print(f"- Release gate (fixed CRITICAL/HIGH only): {gate_n} finding(s). A zero here is not proof of zero risk.")
print("- Artifact checksums: verified before this packet was written.\n")
print("## Decision form (reviewer fills; save as evidence/TD06/APPROVAL.md)\n")
print("```text")
print(f"candidate={facts['candidate']}")
print(f"source_sha={facts['source']}")
print(f"run_url={facts['run_url']}")
print(f"previous={facts['previous']}")
for k in ("reviewer", "decided_at_utc", "decision", "scan_disposition", "rollback_trigger", "reason"):
    print(f"{k}=")
print("```")
PY
echo "review packet: $OUT/REVIEW-PACKET.md"
