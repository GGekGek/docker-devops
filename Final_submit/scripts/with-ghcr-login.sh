#!/usr/bin/env bash
# Usage: scripts/with-ghcr-login.sh <command> [args...]
# Runs a command under a TEMPORARY GHCR login. The token is read silently from the terminal,
# never placed in an argument or in a project file, and removed when the command ends.
set -euo pipefail
if [ "$#" -lt 1 ]; then echo "usage: $0 <command> [args...]" >&2; exit 2; fi
endpoint="$(docker context inspect "$(docker context show)" --format '{{.Endpoints.docker.Host}}')"
case "$endpoint" in
  unix://*) ;;
  *) echo "STOP: use the intended local Engine" >&2; exit 1 ;;
esac
real_config="${DOCKER_CONFIG:-$HOME/.docker}"
export DOCKER_HOST="$endpoint"
unset DOCKER_CONTEXT
DOCKER_CONFIG="$(mktemp -d)"
export DOCKER_CONFIG
cleanup() {
  docker logout ghcr.io >/dev/null 2>&1 || true
  rm -rf -- "$DOCKER_CONFIG"
}
trap cleanup EXIT
if [ -d "$real_config/cli-plugins" ]; then ln -s "$real_config/cli-plugins" "$DOCKER_CONFIG/cli-plugins"; fi
read -r -p 'GitHub username: ' GHCR_USERNAME </dev/tty
read -r -s -p 'GHCR token: ' ghcr_token </dev/tty
printf '\n'
printf '%s' "$ghcr_token" | docker login ghcr.io --username "$GHCR_USERNAME" --password-stdin
unset ghcr_token
"$@"
