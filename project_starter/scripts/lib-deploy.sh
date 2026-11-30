#!/usr/bin/env bash
# Shared helpers for scripts/deploy.sh and scripts/rollback.sh (source it, do not run it).
#
# Contract:
#  - exactly one immutable, lowercase GHCR digest coordinate is accepted;
#  - release state (current + previous) lives in ONE file that is replaced atomically;
#  - images are pulled, never built; the full OCI Git revision is validated;
#  - only delivery-api is recreated; the database container and volume are untouched;
#  - the activated image is verified, including its OCI revision against /version;
#  - an interrupted or failed operation leaves a reviewable marker (pending.env).

PROJECT="${DEPLOY_PROJECT:-docker-delivery}"
STATE_DIR="${DEPLOY_STATE_DIR:-deploy-state}"
STATE_FILE="$STATE_DIR/release-state.env"
PENDING="$STATE_DIR/pending.env"
OPERATION_DONE=0
PG_BEFORE=""
PG_VOLUME=""
DIGEST_REF_RE='^ghcr\.io/[a-z0-9]+([._-][a-z0-9]+)*(/[a-z0-9]+([._-][a-z0-9]+)*)+@sha256:[0-9a-f]{64}$'

utc_now() { date -u +%FT%TZ; }
log()     { printf '%s %s\n' "$(utc_now)" "$*"; }
die()     { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

is_immutable_ref() { [[ "${1:-}" =~ $DIGEST_REF_RE ]]; }
is_full_sha()      { [[ "${1:-}" =~ ^[0-9a-f]{40}$ ]]; }
require_immutable_ref() {
  if ! is_immutable_ref "${1:-}"; then
    printf 'REJECTED: "%s" is not an immutable lowercase GHCR digest (ghcr.io/<owner>/<repo>@sha256:<64 hex>)\n' "${1:-}" >&2
    exit 2
  fi
}

# ---- release state on this host ----
write_atomic() { local f="$1"; shift; printf '%s\n' "$@" > "$f.tmp" && mv -f "$f.tmp" "$f"; }   # rename = atomic
record()       { printf '%s %s\n' "$(utc_now)" "$*" >> "$STATE_DIR/history.log"; }
state_get()    { sed -n "s/^$1=//p" "$STATE_FILE" 2>/dev/null | head -n 1 || true; }
state_write()  { write_atomic "$STATE_FILE" "current=$1" "previous=$2" "updated_at_utc=$(utc_now)"; }   # usage: current previous

state_init() {
  mkdir -p "$STATE_DIR"
  chmod 700 "$STATE_DIR"
  exec 9>"$STATE_DIR/lock"
  flock -n 9 || die "another deployment operation holds the lock"
}

handle_pending_marker() {
  [ -f "$PENDING" ] || return 0
  if [ "${ACK_PENDING:-0}" != 1 ]; then
    echo "BLOCKED: an earlier operation left a marker. Review it, then rerun with ACK_PENDING=1:" >&2
    cat "$PENDING" >&2
    exit 4
  fi
  mv -f "$PENDING" "$STATE_DIR/pending.reviewed.$(date -u +%Y%m%dT%H%M%SZ).env"
  record "pending marker acknowledged and archived by the operator"
}
mark_pending() {      # usage: mark_pending <operation> <from> <to>; written BEFORE any change
  write_atomic "$PENDING" "operation=$1" "status=in-progress" "from=$2" "to=$3" \
    "started_at_utc=$(utc_now)" "pid=$$" "host=$(hostname)"
  record "pending operation=$1 from=$2 to=$3"
}
update_pending_status() {
  [ -f "$PENDING" ] || return 0
  sed -i -e "s/^status=.*/status=$1/" -e '/^updated_at_utc=/d' "$PENDING"
  printf 'updated_at_utc=%s\n' "$(utc_now)" >> "$PENDING"
}
clear_pending() { rm -f "$PENDING"; }

on_signal() {
  OPERATION_DONE=2
  update_pending_status "interrupted-by-SIG$1"
  record "interrupted by SIG$1; marker kept at $PENDING"
  echo "INTERRUPTED by SIG$1: review $PENDING before the next operation" >&2
  exit 130
}
on_exit() {
  local st=$?
  if [ "$OPERATION_DONE" = 0 ] && [ "$st" -ne 0 ] && [ -f "$PENDING" ]; then
    update_pending_status "aborted-exit-$st"
    echo "ABORTED (exit $st): review $PENDING" >&2
  fi
}
install_traps() {
  trap 'on_signal INT' INT
  trap 'on_signal TERM' TERM
  trap 'on_signal HUP' HUP
  trap on_exit EXIT
}

# ---- Docker helpers ----
service_id() {
  docker ps -q --filter "label=com.docker.compose.project=$PROJECT" --filter "label=com.docker.compose.service=$1" | head -n 1 || true
}
running_image() {
  local id
  id="$(service_id delivery-api)"
  [ -n "$id" ] || return 1
  docker inspect --format '{{.Config.Image}}' "$id"
}
image_revision() { docker image inspect "$1" --format '{{index .Config.Labels "org.opencontainers.image.revision"}}' 2>/dev/null || true; }

capture_database_state() {
  local id
  id="$(service_id postgres)"
  [ -n "$id" ] || die "PostgreSQL is not running"
  PG_BEFORE="$(docker inspect --format '{{.Id}} {{.State.StartedAt}}' "$id")"
  PG_VOLUME="$(docker inspect --format '{{range .Mounts}}{{if eq .Destination "/var/lib/postgresql/data"}}{{.Name}}{{end}}{{end}}' "$id")"
  [ -n "$PG_VOLUME" ] || die "PostgreSQL has no named data volume"
}

pull_image() {        # usage: pull_image <ref>; ALLOW_LOCAL_FALLBACK=1 accepts a cached image with the same digest
  local ref="$1" digest="${1#*@}"
  if docker pull --platform "${COURSE_IMAGE_PLATFORM:-linux/amd64}" "$ref"; then
    :
  elif [ "${ALLOW_LOCAL_FALLBACK:-0}" = 1 ] && docker image inspect "$ref" >/dev/null 2>&1; then
    log "WARNING: pull failed, using the locally cached image with the same digest" >&2
  else
    return 1
  fi
  docker image inspect "$ref" --format '{{json .RepoDigests}}' | grep -q "$digest"
}

activate_image() {    # recreates ONLY the API; dependencies, proxy and volumes are not touched
  DELIVERY_API_IMAGE="$1" docker compose -p "$PROJECT" up --detach --no-build --no-deps \
    --force-recreate --wait --wait-timeout 120 delivery-api
}

verify_identity() {   # the OCI revision label must equal what /version reports through the proxy
  local ref="$1" want got i
  want="$(image_revision "$ref")"
  is_full_sha "$want" || { log "identity: the revision label of $ref is not a full 40-hex SHA: [$want]"; return 1; }
  got=""
  for i in $(seq 1 30); do
    got="$(curl --fail --silent --max-time 5 "${VERSION_URL:-http://127.0.0.1:8080/version}" 2>/dev/null \
      | python3 -c 'import json, sys; print(json.load(sys.stdin).get("git_sha", ""))' 2>/dev/null || true)"
    if [ "$got" = "$want" ]; then
      log "identity: /version reports $got, equal to the OCI revision"
      return 0
    fi
    sleep 1
  done
  log "identity: /version reports [$got] but the OCI revision is [$want]"
  return 1
}

verify_activation() { # usage: verify_activation <ref>
  local ref="$1" id actual want got health pg_id rev
  id="$(service_id delivery-api)"
  [ -n "$id" ] || { log "verify: no API container"; return 1; }
  actual="$(docker inspect --format '{{.Config.Image}}' "$id")"
  [ "$actual" = "$ref" ] || { log "verify: container runs $actual, expected $ref"; return 1; }
  want="$(docker image inspect "$ref" --format '{{.Id}}')" || return 1
  got="$(docker inspect --format '{{.Image}}' "$id")"
  [ "$want" = "$got" ] || { log "verify: image id $got differs from the pulled image $want"; return 1; }
  health="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$id")"
  [ "$health" = healthy ] || { log "verify: API health is $health"; return 1; }
  verify_identity "$ref" || return 1
  rev="$(image_revision "$ref")"
  EXPECTED_GIT_SHA="$rev" EXPECTED_IMAGE="$ref" bash -c "${VERIFY_CMD:-bash scripts/smoke.sh}" \
    || { log "verify: smoke check failed"; return 1; }
  pg_id="$(service_id postgres)"
  [ -n "$pg_id" ] || { log "verify: PostgreSQL is gone"; return 1; }
  [ "$(docker inspect --format '{{.Id}} {{.State.StartedAt}}' "$pg_id")" = "$PG_BEFORE" ] \
    || { log "verify: PostgreSQL was recreated or restarted"; return 1; }
  docker volume inspect "$PG_VOLUME" >/dev/null 2>&1 || { log "verify: database volume $PG_VOLUME is missing"; return 1; }
  log "verify: image, health, identity, smoke and database confirmed for $ref"
}

switch_to() {         # 0 only if pulled, activated and verified
  pull_image "$1" || { log "pull failed or digest mismatch for $1"; return 1; }
  activate_image "$1" || { log "activation failed for $1"; return 1; }
  verify_activation "$1"
}
