#!/usr/bin/env bash
# Run: bash scripts/td05-threat-checks.sh 2>&1 | tee evidence/TD05/threat-tests.txt
# No "set -e": every test runs even if an earlier one fails.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

set -a
. scripts/course-env.sh
. ./release.env
set +a

P=docker-delivery
FRONT="${P}_frontend"
BACK="${P}_backend"
SECRET=.secrets/postgres_password
FAILS=0
ok()   { echo "PASS: $1"; }
bad()  { echo "FAIL: $1"; FAILS=$((FAILS + 1)); }
obs()  { echo "OBS : $1"; }

proxy="$(docker compose -p "$P" ps -q proxy)"
api="$(docker compose -p "$P" ps -q delivery-api)"
db="$(docker compose -p "$P" ps -q postgres)"
ALL="$proxy $api $db"

echo "== Host observations =="
echo "date_utc: $(date -u +%FT%TZ)"
echo "user: $(id)"
ls -l /var/run/docker.sock 2>&1
docker context ls
docker info --format 'engine={{.ServerVersion}} os={{.OperatingSystem}} security={{json .SecurityOptions}}'
echo "kernel: $(uname -r)"
if grep -qi microsoft /proc/version; then echo "running under WSL"; else echo "not WSL"; fi
echo "listeners inside this Linux environment on 8080/8000/5432:"
ss -tln | grep -E ':(8080|8000|5432) ' || echo "  none visible here (Docker Desktop publishes ports on the Windows side)"
docker compose -p "$P" port proxy 8080

echo "== 1. Docker daemon exposure =="
if docker inspect $ALL --format '{{range .Mounts}}{{.Source}}{{"\n"}}{{end}}' | grep -q 'docker.sock'; then bad "a container mounts the Docker socket"; else ok "no container mounts docker.sock"; fi
if docker inspect $ALL --format '{{.HostConfig.Privileged}}' | grep -q true; then bad "a container is privileged"; else ok "no privileged container"; fi
if docker inspect $ALL --format '{{.HostConfig.NetworkMode}}' | grep -qx host; then bad "a container uses host networking"; else ok "no container uses host networking"; fi
if docker inspect $ALL --format '{{json .HostConfig.CapAdd}}' | grep -qvE '^(null|\[\])$'; then bad "a container adds Linux capabilities"; else ok "no added capabilities"; fi
for c in $api $db; do
  if [ -n "$(docker port "$c")" ]; then bad "a private service publishes a host port"; else ok "no host port on $(docker inspect "$c" --format '{{.Name}}')"; fi
done

echo "== 2. Database network =="
if [ "$(docker network inspect "$BACK" --format '{{.Internal}}')" = true ]; then ok "backend network is internal"; else bad "backend network is not internal"; fi
members="$(docker network inspect "$BACK" --format '{{range $id, $c := .Containers}}{{$id}}{{"\n"}}{{end}}' | sed '/^$/d' | sort | tr '\n' ' ')"
expected="$(printf '%s\n' "$api" "$db" | sort | tr '\n' ' ')"
if [ "$members" = "$expected" ]; then ok "only delivery-api and postgres are on the backend network"; else bad "backend members differ from api and postgres"; fi
PYCONN='import socket; socket.create_connection(("postgres", 5432), 3)'
if docker run --rm --network "$BACK" --user 10001:10001 --entrypoint python "$DELIVERY_API_IMAGE" -c "$PYCONN" >/dev/null 2>&1; then
  ok "positive control: postgres:5432 is reachable from the backend network"
  if docker run --rm --network "$FRONT" --user 10001:10001 --entrypoint python "$DELIVERY_API_IMAGE" -c "$PYCONN" >/dev/null 2>&1; then
    bad "postgres:5432 is reachable from the frontend network"
  else
    ok "postgres:5432 is NOT reachable from the frontend network (where the proxy lives)"
  fi
else
  bad "positive control failed, so the frontend test would prove nothing"
fi
out="$(docker run --rm --network "$BACK" --entrypoint psql "$POSTGRES_IMAGE" -w -h postgres -U delivery -d delivery -c 'select 1' 2>&1 || true)"
if echo "$out" | grep -qiE 'no password supplied|password authentication failed'; then ok "TCP connection without a password is refused"; else obs "no clear refusal message: $(echo "$out" | head -n 1)"; fi

echo "== 3. Password file =="
perm="$(docker run --rm -v td03-postgres-secret:/s:ro --entrypoint stat "$POSTGRES_IMAGE" -c '%u:%g %a' /s/postgres_password 2>&1)"
echo "owner:group and mode inside the volume: $perm"
case "$perm" in *":10001 440") ok "volume file is group 10001, mode 440";; *) bad "unexpected owner or mode: $perm";; esac
if docker run --rm --user 12345:12345 -v td03-postgres-secret:/s:ro --entrypoint test "$POSTGRES_IMAGE" -r /s/postgres_password; then bad "an arbitrary uid can read the password file"; else ok "an arbitrary uid cannot read the password file"; fi
if [ "$(docker inspect "$api" --format '{{range .Mounts}}{{if eq .Destination "/run/secrets"}}{{.RW}}{{end}}{{end}}')" = false ]; then ok "secret volume is mounted read-only in the API"; else bad "secret volume is writable in the API"; fi
if [ -s "$SECRET" ]; then
  leak=0
  SECRET_ABS="$PWD/$SECRET"
  tmp="$(mktemp)"
  scan() {   # usage: scan <label> <file>; grep exit 0 = value found, 1 = not found, other = tool error
    grep -qF -f "$SECRET_ABS" "$2"
    case $? in
      0) bad "secret value found in $1"; leak=1 ;;
      1) ;;
      *) bad "leak check on $1 could not run, result unknown"; leak=1 ;;
    esac
  }
  docker inspect $ALL > "$tmp" 2>&1 || { bad "docker inspect failed, leak check unreliable"; leak=1; }
  scan "docker inspect output" "$tmp"
  docker compose -p "$P" config > "$tmp" 2>&1 || { bad "docker compose config failed, leak check unreliable"; leak=1; }
  scan "the resolved Compose model" "$tmp"
  docker history --no-trunc "$DELIVERY_API_IMAGE" > "$tmp" 2>&1 || { bad "docker history failed, leak check unreliable"; leak=1; }
  scan "the API image history" "$tmp"
  git grep -qF -f "$SECRET_ABS" -- ':/'
  case $? in
    0) bad "secret value found in tracked files"; leak=1 ;;
    1) ;;
    *) bad "git grep could not run, result unknown"; leak=1 ;;
  esac
  grep -rqF -f "$SECRET_ABS" evidence
  case $? in
    0) bad "secret value found under evidence/"; leak=1 ;;
    1) ;;
    *) bad "grep over evidence/ could not run, result unknown"; leak=1 ;;
  esac
  rm -f "$tmp"
  if [ "$leak" = 0 ]; then ok "secret value absent from inspect output, Compose model, Git, evidence and image history"; fi
else
  obs "host secret file missing or empty: leak checks skipped"
fi

echo "== 4. API and proxy filesystem =="
if [ "$(docker exec "$api" id -u)" = 10001 ]; then ok "API process runs as uid 10001"; else bad "API process is not uid 10001"; fi
obs "ReadonlyRootfs: api=$(docker inspect "$api" --format '{{.HostConfig.ReadonlyRootfs}}') proxy=$(docker inspect "$proxy" --format '{{.HostConfig.ReadonlyRootfs}}')"
obs "SecurityOpt: api=$(docker inspect "$api" --format '{{json .HostConfig.SecurityOpt}}') proxy=$(docker inspect "$proxy" --format '{{json .HostConfig.SecurityOpt}}')"
obs "can the API user write to /app? $(docker exec "$api" sh -c 'touch /app/.td05-probe 2>/dev/null && rm -f /app/.td05-probe && echo writable || echo not-writable')"
if docker exec "$api" sh -c 'touch /run/secrets/.probe' 2>/dev/null; then bad "API can write to /run/secrets"; else ok "API cannot write to /run/secrets"; fi
if [ "$(docker inspect "$proxy" --format '{{range .Mounts}}{{if eq .Destination "/etc/nginx/nginx.conf"}}{{.RW}}{{end}}{{end}}')" = false ]; then ok "proxy configuration is mounted read-only"; else bad "proxy configuration is writable"; fi

echo "== 5. Image identity =="
if [ "$(docker inspect "$api" --format '{{.Config.Image}}')" = "$DELIVERY_API_IMAGE" ]; then ok "running API image equals release.env"; else bad "running API image differs from release.env"; fi
if docker compose -p "$P" config --images | grep -qv '@sha256:'; then bad "an image reference is not digest-pinned"; else ok "all image references are digest-pinned"; fi
if docker image inspect "$DELIVERY_API_IMAGE" --format '{{json .RepoDigests}}' | grep -q "${DELIVERY_API_IMAGE#*@}"; then ok "local repo digest matches the digest in release.env"; else bad "local repo digest differs from release.env"; fi
rev="$(docker image inspect "$DELIVERY_API_IMAGE" --format '{{index .Config.Labels "org.opencontainers.image.revision"}}')"
if [ "$rev" = "$(cat evidence/TD02/release-sha.txt)" ]; then ok "OCI revision label equals the recorded build SHA"; else bad "OCI revision label differs from the recorded build SHA"; fi
if git cat-file -e "$rev^{commit}" 2>/dev/null; then
  if git diff --quiet "$rev" HEAD -- Dockerfile .dockerignore requirements.txt wsgi.py app db; then
    ok "files that go into the image are identical between the label commit and HEAD"
  else
    bad "files that go into the image differ between the label commit and HEAD"
  fi
else
  bad "the label commit is not in this repository"
fi

echo "== 6. Runtime dependency: gunicorn =="
locked="$(grep -i -m1 '^gunicorn==' requirements.txt | sed -E 's/^gunicorn==([^ ;\\]+).*/\1/')"
installed="$(docker exec "$api" python -c 'import importlib.metadata as m; print(m.version("gunicorn"))')"
echo "locked=$locked installed=$installed hashed requirement lines=$(grep -c -- '--hash=sha256:' requirements.txt)"
if [ -n "$locked" ] && [ "$locked" = "$installed" ]; then ok "installed gunicorn equals the locked version"; else bad "installed gunicorn differs from requirements.txt"; fi

echo "== Non-assessed example: public documentation page =="
DOC_URL="${DOC_URL:-https://docs.docker.com/compose/}"
code="$(curl --silent --location --max-time 10 --output /dev/null --write-out '%{http_code}' "$DOC_URL" || echo 000)"
echo "checked_at_utc=$(date -u +%FT%TZ) url=$DOC_URL status=$code"
if [ "$code" = 200 ]; then ok "documentation link resolves"; else bad "documentation link does not resolve (status $code)"; fi

echo "== Summary: $FAILS failed check(s) =="
