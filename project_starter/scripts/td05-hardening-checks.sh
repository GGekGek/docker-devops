#!/usr/bin/env bash
# Run: bash scripts/td05-hardening-checks.sh 2>&1 | tee evidence/TD05/hardening-checks.txt
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
set -a; . scripts/course-env.sh; . ./release.env; set +a
P=docker-delivery
FAILS=0
ok()  { echo "PASS: $1"; }
bad() { echo "FAIL: $1"; FAILS=$((FAILS + 1)); }

check_service() {   # usage: check_service <service> <user> <read-only: yes|no>
  local s="$1" user="$2" ro="$3" cid st
  cid="$(docker compose -p "$P" ps -q "$s")"
  if [ -z "$cid" ]; then bad "$s has no container"; return; fi
  echo "-- $s"
  if [ "$(docker inspect "$cid" --format '{{.Config.User}}')" = "$user" ]; then ok "$s configured user is $user"; else bad "$s configured user is not $user"; fi
  if [ "$(docker exec "$cid" id -u)" = "${user%%:*}" ]; then ok "$s process uid is ${user%%:*}"; else bad "$s process is not uid ${user%%:*}"; fi
  if docker inspect "$cid" --format '{{json .HostConfig.CapDrop}}' | grep -q '"ALL"'; then ok "$s drops all capabilities"; else bad "$s does not drop ALL"; fi
  if docker inspect "$cid" --format '{{json .HostConfig.CapAdd}}' | grep -qE '^(null|\[\])$'; then ok "$s adds no capability"; else bad "$s adds capabilities"; fi
  st="$(docker exec "$cid" sh -c 'grep -E "^(CapEff|NoNewPrivs):" /proc/1/status')"
  echo "   PID 1 status: $(echo "$st" | tr '\n' ' ' | tr -s '[:space:]' ' ')"
  if echo "$st" | grep -qE 'CapEff:[[:space:]]+0000000000000000'; then ok "$s PID 1 has no effective capability"; else bad "$s PID 1 has effective capabilities"; fi
  if echo "$st" | grep -qE 'NoNewPrivs:[[:space:]]+1'; then ok "$s PID 1 has NoNewPrivs=1"; else bad "$s PID 1 can gain privileges"; fi
  if [ "$ro" = yes ]; then
    if docker exec "$cid" sh -c 'grep -qE "^[^ ]+ / [^ ]+ ro[, ]" /proc/mounts'; then ok "$s root filesystem is mounted read-only"; else bad "$s root filesystem is writable"; fi
    if docker exec --user 0 "$cid" sh -c 'touch /.td05-probe && rm -f /.td05-probe' 2>/dev/null; then bad "$s root can write to /"; else ok "$s cannot write to / even as root"; fi
    if docker exec "$cid" sh -c 'touch /tmp/.td05-probe && rm -f /tmp/.td05-probe' 2>/dev/null; then ok "$s can write to its tmpfs /tmp"; else bad "$s cannot write to /tmp"; fi
  else
    echo "OBS : $s root filesystem is writable by design (documented runtime exception)"
  fi
  for k in Memory NanoCpus PidsLimit; do
    v="$(docker inspect "$cid" --format "{{.HostConfig.$k}}")"
    if [ "$v" -gt 0 ] 2>/dev/null; then ok "$s $k limit is $v"; else bad "$s has no $k limit"; fi
  done
}

check_service proxy 101:101 yes
check_service delivery-api 10001:10001 yes
check_service postgres 70:70 no

echo "== Publication =="
if [ "$(docker compose -p "$P" port proxy 8080)" = "127.0.0.1:8080" ]; then ok "proxy published on 127.0.0.1:8080 only"; else bad "proxy publication differs"; fi
for s in delivery-api postgres; do
  if [ -z "$(docker port "$(docker compose -p "$P" ps -q "$s")")" ]; then ok "$s publishes no host port"; else bad "$s publishes a host port"; fi
done

echo "== Secret mounts =="
for s in delivery-api postgres; do
  rw="$(docker inspect "$(docker compose -p "$P" ps -q "$s")" --format '{{range .Mounts}}{{if eq .Destination "/run/secrets"}}{{.RW}}{{end}}{{end}}')"
  if [ "$rw" = false ]; then ok "$s mounts the secret read-only"; else bad "$s secret mount is writable or missing"; fi
done
if docker inspect "$(docker compose -p "$P" ps -q proxy)" --format '{{range .Mounts}}{{.Destination}} {{end}}' | grep -q '/run/secrets'; then bad "proxy mounts the secret"; else ok "proxy does not mount the secret"; fi

echo "== Requests through the proxy =="
for ep in healthz readyz version; do
  echo "GET /$ep -> $(curl --silent --show-error --max-time 5 -w ' [HTTP %{http_code}]' "http://127.0.0.1:8080/$ep")"
done

echo "== Resource use against limits =="
docker stats --no-stream --format 'table {{.Name}}\t{{.MemUsage}}\t{{.CPUPerc}}\t{{.PIDs}}'
echo "== Summary: $FAILS failed check(s) =="
