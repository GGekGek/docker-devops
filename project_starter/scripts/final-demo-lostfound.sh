#!/usr/bin/env bash
# Usage: scripts/final-demo-lostfound.sh <ghcr.io/owner/repo/delivery-api@sha256:digest-of-the-green-CI-image>
#
# Final-project demo "Campus Lost and Found": three days at the desk, compressed.
#   Monday    reception records a found item (keys, room B204) and notes its ID
#   Tuesday   IT deploys the new release G; a post-deploy check FAILS; deploy.sh recovers to P
#             then G is deployed for real, and rollback.sh is exercised explicitly (G -> P)
#   Wednesday reception reads the SAME record; /version shows the previous release
# Finally G is deployed again so the stack ends on the scanned, CI-built release.
#
# HONEST LIMIT: the failing check is a FAULT INJECTION (VERIFY_CMD refuses only the candidate G).
# The recovery logic, state files and database checks are the real ones from deploy.sh/rollback.sh.
# Nothing here touches the database volume, secrets or any other container.
set -Eeuo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
. scripts/lib-deploy.sh

[ "$#" -eq 1 ] || { echo "usage: $0 <immutable GHCR digest of the new release G>" >&2; exit 2; }
G="$1"
require_immutable_ref "$G"

BASE="${BASE_URL:-http://127.0.0.1:${COURSE_HTTP_PORT:-8080}}"
OUT="evidence/FINAL/demo-lostfound/$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$OUT"
exec > >(tee -a "$OUT/transcript.txt") 2>&1

step() { printf '\n===== %s =====\n' "$*"; }
version_json() { curl --fail --silent --max-time 5 "$BASE/version"; }
sha_of()       { python3 -c 'import json,sys; print(json.load(sys.stdin).get("git_sha",""))'; }
expect_exit()  { # usage: expect_exit <wanted> <command...>   (never aborts the script; records the code)
  local want="$1"; shift
  set +e; "$@"; local rc=$?; set -e
  echo "exit code: $rc (expected $want)"
  [ "$rc" -eq "$want" ] || { echo "UNEXPECTED exit code, stopping: nothing is hidden or retried" >&2; exit 1; }
}

step "0. Preflight"
set -a; . scripts/course-env.sh; set +a
P="$(running_image)" || die "the stack is not running"
is_immutable_ref "$P" || die "the running image is not an immutable digest: $P"
[ "${G%@*}" = "${P%@*}" ] || die "G is not from the same repository as the running image"
[ "$G" != "$P" ] || die "G equals the running image; give the new CI digest"
# Fail early and loudly if G cannot be pulled (wrong digest, no login): no demo step may pass for the wrong reason.
docker pull --platform "${COURSE_IMAGE_PLATFORM:-linux/amd64}" "$G" >/dev/null \
  || die "cannot pull G. Use the REAL digest of the green CI image and log in to GHCR first (scripts/with-ghcr-login.sh)"
G_REV="$(image_revision "$G")"
is_full_sha "$G_REV" || die "G has no full 40-hex OCI revision label: [$G_REV]"
echo "G OCI revision = $G_REV"
P_SHA="$(version_json | sha_of)"
echo "P (running)  = $P"
echo "G (candidate)= $G"
echo "P /version git_sha = $P_SHA"
printf 'P=%s\nG=%s\nP_git_sha=%s\n' "$P" "$G" "$P_SHA" > "$OUT/releases.env"

step "1. MONDAY: reception records the keys (fictitious data, no personal data)"
CREATED="$(curl --fail --silent --show-error --max-time 5 -X POST "$BASE/api/items" \
  -H 'Content-Type: application/json' -d '{"name":"Set of keys - room B204 (demo)"}')"
echo "$CREATED" | tee "$OUT/monday-created.json"
ID="$(printf '%s' "$CREATED" | python3 -c 'import json,sys; print(json.load(sys.stdin)["id"])')"
echo "item id = $ID"
curl --fail --silent --max-time 5 "$BASE/api/items/$ID" > "$OUT/monday-record.json"
cat "$OUT/monday-record.json"

compare_record() { # usage: compare_record <label>: the record must be byte-equivalent to Monday's
  curl --fail --silent --max-time 5 "$BASE/api/items/$ID" > "$OUT/$1-record.json"
  python3 - "$OUT/monday-record.json" "$OUT/$1-record.json" <<'PY'
import json, sys
a, b = (json.load(open(p)) for p in sys.argv[1:3])
if a != b:
    raise SystemExit(f"RECORD DIFFERS: {a} != {b}")
print("RECORD UNCHANGED: id", a["id"], "name", repr(a["name"]))
PY
}

step "2. TUESDAY a: deploy G with a failing post-deploy check (fault injection) -> automatic recovery to P"
FAIL_CHECK='test "$EXPECTED_IMAGE" != "'"$G"'"'      # fails only while G is the candidate
VERIFY_CMD="$FAIL_CHECK" expect_exit 1 bash scripts/deploy.sh "$G"
echo "running now: $(running_image)"
[ "$(running_image)" = "$P" ] || die "the API is not back on P"
[ "$(version_json | sha_of)" = "$P_SHA" ] || die "/version does not report P's revision"
cp deploy-state/last-failure.env "$OUT/tuesday-a-last-failure.env"
cat "$OUT/tuesday-a-last-failure.env"
# exit 1 alone also means "pull failed": require the REAL cause and a recovery.
grep -q '^reason=verification failed$' "$OUT/tuesday-a-last-failure.env" \
  && grep -q '^recovered=yes$' "$OUT/tuesday-a-last-failure.env" \
  && grep -q "^candidate=$G\$" "$OUT/tuesday-a-last-failure.env" \
  || die "the failure was not a failed verification followed by a recovery; this step is NOT proven"
echo "PROVEN: G failed verification and deploy.sh recovered to P"
compare_record tuesday-a

step "3. TUESDAY b: deploy G for real (the check passes)"
expect_exit 0 bash scripts/deploy.sh "$G"
G_SHA="$(version_json | sha_of)"
echo "G /version git_sha = $G_SHA"
[ "$G_SHA" != "$P_SHA" ] || die "G and P report the same revision: the test proves nothing"
echo "G_git_sha=$G_SHA" >> "$OUT/releases.env"
compare_record tuesday-b

step "4. TUESDAY c: operator rollback G -> P (rollback.sh)"
expect_exit 0 bash scripts/rollback.sh
[ "$(running_image)" = "$P" ] || die "rollback did not restore P"

step "5. WEDNESDAY: the student comes back. CHECK 1 previous version, CHECK 2 original record"
V="$(version_json)"; echo "$V" | tee "$OUT/wednesday-version.json"
[ "$(printf '%s' "$V" | sha_of)" = "$P_SHA" ] && echo "CHECK 1 PASS: previous version running ($P_SHA)" || die "CHECK 1 FAIL"
compare_record wednesday && echo "CHECK 2 PASS: original record available"

step "6. Finish on the new release G"
expect_exit 0 bash scripts/deploy.sh "$G"
[ "$(running_image)" = "$G" ] || die "G is not running"
compare_record final
cp deploy-state/release-state.env "$OUT/final-release-state.env"
cp deploy-state/history.log "$OUT/history.log" 2>/dev/null || true
echo "final state:"; cat "$OUT/final-release-state.env"

( cd "$OUT" && find . -maxdepth 1 -type f ! -name sha256sums.txt -printf '%f\n' | sort | xargs sha256sum > sha256sums.txt )
echo
echo "DEMO COMPLETE. Evidence: $OUT  (no secret, token or database dump is stored there)"
