#!/usr/bin/env bash
# Usage: scripts/rollback.sh          (no argument)
# Requires recorded current and previous immutable image coordinates. Pulls and activates the
# previous digest (a recreate, never a restart), verifies its OCI revision against /version,
# runs the regression, and only then exchanges current/previous atomically.
# Exit codes: 2 rejected or no usable state, 3 rollback failed, 4 pending marker, 5 state/running disagree.
set -Eeuo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
. scripts/lib-deploy.sh

if [ "$#" -ne 0 ]; then
  echo "REJECTED: rollback.sh takes no argument; the target is the recorded previous release" >&2
  exit 2
fi

set -a; . scripts/course-env.sh; set +a
state_init
if [ ! -f "$STATE_FILE" ]; then
  echo "BLOCKED: no recorded release state; a rollback needs a current and a previous release" >&2
  exit 2
fi
CURRENT="$(state_get current)"
PREVIOUS="$(state_get previous)"
if ! is_immutable_ref "$CURRENT" || ! is_immutable_ref "$PREVIOUS"; then
  echo "BLOCKED: current=[$CURRENT] previous=[$PREVIOUS]; both must be immutable GHCR digests" >&2
  exit 2
fi
handle_pending_marker

RUNNING="$(running_image)" || die "no running API container"
if [ "$RUNNING" != "$CURRENT" ]; then
  echo "BLOCKED: the state records current=$CURRENT but $RUNNING is running." >&2
  echo "Review, then restore the recorded release deliberately before retrying:" >&2
  echo "  DELIVERY_API_IMAGE=$CURRENT docker compose -p $PROJECT up --detach --no-build --no-deps --force-recreate --wait delivery-api" >&2
  exit 5
fi

capture_database_state
mark_pending rollback "$CURRENT" "$PREVIOUS"
install_traps

log "rolling back $CURRENT to $PREVIOUS"
if switch_to "$PREVIOUS" && bash -c "${REGRESSION_CMD:-bash scripts/regression.sh}"; then
  state_write "$PREVIOUS" "$CURRENT"     # atomic exchange, only after recovery and regression passed
  record "rolled back from $CURRENT to $PREVIOUS"
  clear_pending
  OPERATION_DONE=1
  log "ROLLED BACK to $PREVIOUS (replaced release $CURRENT recorded as previous)"
  exit 0
fi
update_pending_status rollback-failed
OPERATION_DONE=1
record "ROLLBACK FAILED from=$CURRENT to=$PREVIOUS; state not exchanged"
echo "ROLLBACK FAILED: review $PENDING. The state was not exchanged and the database volume was not touched." >&2
exit 3
