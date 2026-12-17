#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
MODE="${1:-}"

# Export the pinned image references so Compose can interpolate them.
set -a
. scripts/course-env.sh
. ./release.env
set +a
: "${NGINX_IMAGE:?NGINX_IMAGE is missing from course-env.sh}"

PROJECT=docker-delivery
OLD_NET=td03-private
OLD_CONTAINERS="td03-delivery-api td03-postgres"
OLD_VOLUMES="td03-postgres-data td03-postgres-secret"
OUT=evidence/TD04
mkdir -p "$OUT"

stop_here() {
  echo "STOP: $1" >&2
  echo "Do not continue; ask for help before attaching or removing anything." >&2
  exit 1
}

label_of() {   # usage: label_of <container|network|volume> <name> <label>
  case "$1" in
    container) docker inspect "$2" --format "{{index .Config.Labels \"$3\"}}" ;;
    *)         docker "$1" inspect "$2" --format "{{index .Labels \"$3\"}}" ;;
  esac
}

check_owned() {   # usage: check_owned <kind> <name>
  local lab env
  lab="$(label_of "$1" "$2" course.lab)"
  env="$(label_of "$1" "$2" course.environment)"
  if [ "$lab" != "TD03" ] || [ "$env" != "course-lab" ]; then
    stop_here "$1 $2 has course.lab=$lab and course.environment=$env (expected TD03 and course-lab)"
  fi
  echo "ok: $1 $2 is labelled TD03 / course-lab"
}

inspect_old() {
  {
    echo "== docker volume ls =="
    docker volume ls
    echo "== old containers =="
    for c in $OLD_CONTAINERS; do
      if docker inspect "$c" >/dev/null 2>&1; then
        docker inspect "$c" --format '{{.Name}} {{json .Config.Labels}}'
      else
        echo "$c: not present"
      fi
    done
    echo "== old network =="
    if docker network inspect "$OLD_NET" >/dev/null 2>&1; then
      docker network inspect "$OLD_NET" --format '{{.Name}} {{json .Labels}}'
    else
      echo "$OLD_NET: not present"
    fi
    echo "== named volumes to keep =="
    for v in $OLD_VOLUMES; do
      docker volume inspect "$v" --format '{{.Name}} {{json .Labels}}' || echo "$v: MISSING"
    done
  } 2>&1 | tee "$OUT/td03-objects-before.txt"
}

check_all() {
  for c in $OLD_CONTAINERS; do
    if docker inspect "$c" >/dev/null 2>&1; then check_owned container "$c"; fi
  done
  if docker network inspect "$OLD_NET" >/dev/null 2>&1; then check_owned network "$OLD_NET"; fi
  for v in $OLD_VOLUMES; do
    docker volume inspect "$v" >/dev/null 2>&1 || stop_here "volume $v does not exist"
    check_owned volume "$v"
  done
}

validate_model() {
  docker compose -p "$PROJECT" config --quiet
  docker compose -p "$PROJECT" config > "$OUT/resolved-compose.yaml"
  docker compose -p "$PROJECT" config --format json | python3 -c '
import json, sys
m = json.load(sys.stdin)
svcs = m["services"]
assert sorted(svcs) == ["delivery-api", "postgres", "proxy"], sorted(svcs)
published = [(n, p) for n, s in svcs.items() for p in s.get("ports", [])]
assert len(published) == 1, published
name, p = published[0]
assert name == "proxy" and p.get("host_ip") == "127.0.0.1" and str(p.get("published")) == "8080", published
vols = m.get("volumes", {})
names = sorted(v["name"] for v in vols.values())
assert names == ["td03-postgres-data", "td03-postgres-secret"], vols
assert all(v.get("external") for v in vols.values()), vols
print("services:", ", ".join(sorted(svcs)))
print("host publication: %s -> %s:%s" % (name, p["host_ip"], p["published"]))
print("external volumes:", ", ".join(names))
print("model checks passed")
' | tee "$OUT/model-checks.txt"
  if grep -q "POSTGRES_PASSWORD:" "$OUT/resolved-compose.yaml"; then
    stop_here "a password value appears in the resolved model"
  fi
  if test -s .secrets/postgres_password && grep -qF -f .secrets/postgres_password "$OUT/resolved-compose.yaml"; then
    stop_here "the secret value appears in the resolved model"
  fi
  echo "no password value in the resolved model"
  docker run --rm -v "$PWD/nginx/nginx.conf:/etc/nginx/nginx.conf:ro" "$NGINX_IMAGE" nginx -t
}

retire_old() {
  check_all
  validate_model
  for c in $OLD_CONTAINERS; do
    if docker inspect "$c" >/dev/null 2>&1; then
      docker stop "$c" >/dev/null
      docker rm "$c" >/dev/null
      echo "removed container $c"
    fi
  done
  if docker network inspect "$OLD_NET" >/dev/null 2>&1; then
    attached="$(docker network inspect "$OLD_NET" --format '{{range .Containers}}{{.Name}} {{end}}')"
    [ -z "$attached" ] || stop_here "network $OLD_NET still has attached containers: $attached"
    docker network rm "$OLD_NET" >/dev/null
    echo "removed network $OLD_NET"
  fi
  {
    echo "== TD03 containers left (none expected) =="
    docker ps -a --filter label=course.lab=TD03 --format '{{.Names}}'
    echo "== volumes kept =="
    for v in $OLD_VOLUMES; do
      docker volume inspect "$v" --format '{{.Name}} {{json .Labels}}'
    done
  } | tee "$OUT/td03-retired.txt"
}

case "$MODE" in
  check)
    inspect_old
    check_all
    validate_model
    echo "All checks passed. Nothing was removed."
    ;;
  retire)
    inspect_old
    retire_old
    echo "Old TD3 containers and network removed. Volumes untouched."
    ;;
  *)
    echo "usage: bash scripts/td04-prepare.sh check|retire" >&2
    exit 1
    ;;
esac
