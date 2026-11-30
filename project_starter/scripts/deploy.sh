#!/usr/bin/env bash
# Usage: scripts/deploy.sh <ghcr.io/owner/repo@sha256:digest>     (exactly one argument)
# Pulls the candidate (never builds on this host), validates its full OCI Git revision,
# keeps the previous digest, updates only delivery-api, runs identity-aware checks and
# recovers to the recorded release if verification fails. Database volumes are untouched.
# Exit codes: 1 failed (recovered or nothing changed), 2 rejected, 3 recovery failed,
# 4 pending marker present, 5 recorded state and running image disagree.
set -Eeuo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
. scripts/lib-deploy.sh

if [ "$#" -ne 1 ]; then
  echo "REJECTED: exactly one image coordinate is required (ghcr.io/<owner>/<repo>@sha256:<64 hex>)" >&2
  exit 2
fi
CANDIDATE="$1"
require_immutable_ref "$CANDIDATE"     # no Docker call and no state change before this passes

set -a; . scripts/course-env.sh; set +a
state_init
handle_pending_marker

P="$(running_image)" || die "no running API container to deploy over"
if ! is_immutable_ref "$P"; then
  echo "BLOCKED: the running API image is not an immutable GHCR digest: $P" >&2
  exit 1
fi
if [ ! -f "$STATE_FILE" ]; then
  state_write "$P" ""
  record "bootstrap current=$P"
fi
if [ "$(state_get current)" != "$P" ]; then
  echo "BLOCKED: the state records current=$(state_get current) but $P is running; review before deploying" >&2
  exit 5
fi
if [ "${CANDIDATE%@*}" != "${P%@*}" ]; then
  echo "REJECTED: the candidate is not from the same image repository as the running release (${P%@*})" >&2
  exit 2
fi
if [ "$CANDIDATE" = "$P" ]; then
  log "candidate equals the running image; nothing to do"
  exit 0
fi

capture_database_state
mark_pending deploy "$P" "$CANDIDATE"
install_traps
if [ "${DEPLOY_TEST_PAUSE:-0}" -gt 0 ]; then sleep "$DEPLOY_TEST_PAUSE" & wait $!; fi   # test hook only

fail_clean() {       # a failure before activation: the running stack was not changed
  write_atomic "$STATE_DIR/last-failure.env" "at_utc=$(utc_now)" "operation=deploy" \
    "candidate=$CANDIDATE" "running=$P" "reason=$1" "recovered=not-needed"
  record "deploy failed before activation: $1"
  clear_pending
  OPERATION_DONE=1
  echo "FAILED: $1" >&2
  exit 1
}

log "pulling $CANDIDATE"
pull_image "$CANDIDATE" || fail_clean "pull failed or the pulled digest does not match; nothing was changed"
rev="$(image_revision "$CANDIDATE")"
is_full_sha "$rev" || fail_clean "the OCI revision label is not a full 40-hex Git SHA: [$rev]"
if [ -n "${EXPECTED_REVISION:-}" ] && [ "$rev" != "$EXPECTED_REVISION" ]; then
  fail_clean "the OCI revision $rev differs from EXPECTED_REVISION"
fi
log "candidate revision: $rev"

log "activating $CANDIDATE"
if activate_image "$CANDIDATE" && verify_activation "$CANDIDATE"; then
  state_write "$CANDIDATE" "$P"          # atomic: current=candidate, previous=the release it replaced
  record "deployed candidate=$CANDIDATE revision=$rev previous=$P"
  clear_pending
  OPERATION_DONE=1
  log "DEPLOYED $CANDIDATE (previous $P recorded)"
  exit 0
fi

log "candidate failed verification; recovering to the recorded release $P"
update_pending_status recovering
if switch_to "$P"; then
  write_atomic "$STATE_DIR/last-failure.env" "at_utc=$(utc_now)" "operation=deploy" \
    "candidate=$CANDIDATE" "running=$P" "reason=verification failed" "recovered=yes"
  record "candidate $CANDIDATE failed verification; recovered to $P"
  clear_pending
  OPERATION_DONE=1
  echo "FAILED: candidate $CANDIDATE did not pass verification; recovered to $P" >&2
  exit 1
fi
update_pending_status recovery-failed
OPERATION_DONE=1
record "RECOVERY FAILED candidate=$CANDIDATE recorded=$P"
echo "RECOVERY FAILED: review $PENDING; the database volume was not touched" >&2
exit 3
