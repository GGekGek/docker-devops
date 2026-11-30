#!/usr/bin/env bash
# Runtime contract verifier. It inspects the RUNNING Compose project and rejects
# any violated requirement (exit 1); exit 0 only when every check passes.
# Checked: private API/database, loopback-only proxy, file secrets, bounded
# resources, required hardening. CONTRACT_PROJECT selects another project.
set -Eeuo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

PROJECT="${CONTRACT_PROJECT:-docker-delivery}"
VIOLATIONS=0
ok()  { printf 'PASS: %s\n' "$1"; }
bad() { printf 'VIOLATION: %s\n' "$1" >&2; VIOLATIONS=$((VIOLATIONS + 1)); }

declare -A ID
for s in proxy delivery-api postgres; do
  ID[$s]="$(docker ps -q --filter "label=com.docker.compose.project=$PROJECT" --filter "label=com.docker.compose.service=$s" | head -n 1 || true)"
  if [ -n "${ID[$s]}" ]; then ok "service $s is running"; else bad "service $s is not running"; fi
done

id_of() { printf '%s' "${ID[$1]:-}"; }
have()  { [ -n "${ID[$1]:-}" ]; }
fmt()   { docker inspect --format "$2" "$1" 2>/dev/null || true; }   # usage: fmt <container> <go template>

bindings() { fmt "$(id_of "$1")" '{{range $p, $b := .NetworkSettings.Ports}}{{range $b}}{{.HostIp}}:{{.HostPort}}->{{$p}} {{end}}{{end}}'; }
nets()     { fmt "$(id_of "$1")" '{{range $n, $v := .NetworkSettings.Networks}}{{$n}} {{end}}'; }

echo "== 1. Publication: only the proxy, only on loopback =="
if have proxy; then
  b="$(bindings proxy)"
  if [ -z "$b" ]; then
    bad "proxy publishes no host port"
  else
    beyond=0
    for x in $b; do
      case "$x" in 127.0.0.1:*|::1:*) ;; *) beyond=1 ;; esac
    done
    if [ "$beyond" = 0 ]; then ok "proxy is published on loopback only: $b"; else bad "proxy is published beyond loopback: $b"; fi
  fi
fi
for s in delivery-api postgres; do
  have "$s" || continue
  b="$(bindings "$s")"
  if [ -z "$b" ]; then ok "$s publishes no host port"; else bad "$s publishes host ports: $b"; fi
done

echo "== 2. Private networks: the database is reachable only by the API =="
if have postgres; then
  for n in $(nets postgres); do
    if [ "$(docker network inspect "$n" --format '{{.Internal}}' 2>/dev/null || true)" = true ]; then
      ok "postgres network $n is internal"
    else
      bad "postgres is attached to the non-internal network $n"
    fi
  done
  if have proxy; then
    shared=""
    for n in $(nets proxy); do
      for m in $(nets postgres); do
        if [ "$n" = "$m" ]; then shared="$shared $n"; fi
      done
    done
    if [ -z "$shared" ]; then ok "proxy and postgres share no network"; else bad "proxy and postgres share a network:$shared"; fi
  fi
fi

echo "== 3. File secrets =="
for s in delivery-api postgres; do
  have "$s" || continue
  c="$(id_of "$s")"
  e="$(fmt "$c" '{{range .Config.Env}}{{println .}}{{end}}')"
  if printf '%s\n' "$e" | grep -q '^POSTGRES_PASSWORD='; then
    bad "$s receives the password through its environment"
  else
    ok "$s has no password value in its environment"
  fi
  f="$(printf '%s\n' "$e" | sed -n 's/^POSTGRES_PASSWORD_FILE=//p' | head -n 1)"
  if [ -z "$f" ]; then bad "$s has no POSTGRES_PASSWORD_FILE"; continue; fi
  ok "$s reads the password from the file $f"
  dir="$(dirname "$f")"
  rw="$(fmt "$c" "{{range .Mounts}}{{if eq .Destination \"$dir\"}}{{.RW}}{{end}}{{end}}")"
  if [ "$rw" = false ]; then ok "$s mounts $dir read-only"; else bad "$s does not mount $dir read-only (RW=$rw)"; fi
  if docker exec "$c" sh -c 'test -r "$1"' sh "$f" 2>/dev/null; then ok "$s can read $f"; else bad "$s cannot read $f"; fi
  mode="$(docker exec "$c" stat -c '%a' "$f" 2>/dev/null || true)"
  case "$mode" in
    *0) ok "secret file mode $mode gives nothing to other users" ;;
    *)  bad "secret file mode '$mode' is readable by other users or unknown" ;;
  esac
done
if have proxy; then
  if fmt "$(id_of proxy)" '{{range .Mounts}}{{.Destination}} {{end}}' | grep -q '/run/secrets'; then
    bad "proxy mounts the secret directory"
  else
    ok "proxy does not mount the secret directory"
  fi
fi

echo "== 4. Bounded resources =="
for s in proxy delivery-api postgres; do
  have "$s" || continue
  c="$(id_of "$s")"
  mem="$(fmt "$c" '{{.HostConfig.Memory}}')"
  swap="$(fmt "$c" '{{.HostConfig.MemorySwap}}')"
  cpu="$(fmt "$c" '{{.HostConfig.NanoCpus}}')"
  pids="$(fmt "$c" '{{.HostConfig.PidsLimit}}')"
  if [ "${mem:-0}" -gt 0 ] 2>/dev/null; then ok "$s memory limit is $mem"; else bad "$s has no memory limit"; fi
  if [ -n "$swap" ] && [ "$swap" = "$mem" ]; then ok "$s swap equals memory (no extra swap)"; else bad "$s swap ($swap) differs from memory ($mem)"; fi
  if [ "${cpu:-0}" -gt 0 ] 2>/dev/null; then ok "$s CPU limit is $cpu nano-CPUs"; else bad "$s has no CPU limit"; fi
  if [ "${pids:-0}" -gt 0 ] 2>/dev/null; then ok "$s process limit is $pids"; else bad "$s has no process limit"; fi
done

echo "== 5. Required hardening =="
for s in proxy delivery-api postgres; do
  have "$s" || continue
  c="$(id_of "$s")"
  user="$(fmt "$c" '{{.Config.User}}')"
  case "${user%%:*}" in
    ""|0|root) bad "$s runs as root or has no configured user ('$user')" ;;
    *)         ok "$s configured user is $user" ;;
  esac
  if [ "$(fmt "$c" '{{.HostConfig.Privileged}}')" = true ]; then bad "$s is privileged"; else ok "$s is not privileged"; fi
  if fmt "$c" '{{json .HostConfig.CapDrop}}' | grep -q '"ALL"'; then ok "$s drops all capabilities"; else bad "$s does not drop ALL capabilities"; fi
  if fmt "$c" '{{json .HostConfig.CapAdd}}' | grep -qvE '^(null|\[\])$'; then bad "$s adds capabilities"; else ok "$s adds no capability"; fi
  if fmt "$c" '{{json .HostConfig.SecurityOpt}}' | grep -q 'no-new-privileges'; then ok "$s sets no-new-privileges"; else bad "$s lacks no-new-privileges"; fi
  if fmt "$c" '{{range .Mounts}}{{.Source}} {{end}}' | grep -q 'docker.sock'; then bad "$s mounts the Docker socket"; else ok "$s does not mount the Docker socket"; fi
  if [ "$(fmt "$c" '{{.HostConfig.NetworkMode}}')" = host ]; then bad "$s uses host networking"; else ok "$s does not use host networking"; fi
  case "$s" in
    proxy|delivery-api)
      if [ "$(fmt "$c" '{{.HostConfig.ReadonlyRootfs}}')" = true ]; then ok "$s root filesystem is read-only"; else bad "$s root filesystem is writable"; fi
      ;;
  esac
  st="$(docker exec "$c" sh -c 'grep -E "^(CapEff|NoNewPrivs):" /proc/1/status' 2>/dev/null || true)"
  if printf '%s\n' "$st" | grep -qE 'CapEff:[[:space:]]+0000000000000000'; then ok "$s PID 1 has no effective capability"; else bad "$s PID 1 has effective capabilities"; fi
  if printf '%s\n' "$st" | grep -qE 'NoNewPrivs:[[:space:]]+1'; then ok "$s PID 1 has NoNewPrivs=1"; else bad "$s PID 1 can gain privileges"; fi
  case "$(fmt "$c" '{{.Config.Image}}')" in
    *@sha256:*) ok "$s image is pinned by digest" ;;
    *)          bad "$s image is not pinned by digest" ;;
  esac
done

if [ "$VIOLATIONS" -gt 0 ]; then
  printf 'RUNTIME CONTRACT VIOLATED: %s violation(s)\n' "$VIOLATIONS" >&2
  exit 1
fi
printf 'RUNTIME CONTRACT SATISFIED\n'
