#!/usr/bin/env bash
# Run: bash scripts/td05-denial-checks.sh 2>&1 | tee evidence/TD05/denial-summary.txt
# No "set -e": every check runs and every output file is kept.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
set -a; . scripts/course-env.sh; . ./release.env; set +a

P=docker-delivery
OUT=evidence/TD05
SECRET_FILE=/run/secrets/postgres_password
FAILS=0
ok()  { echo "PASS: $1"; }
bad() { echo "FAIL: $1"; FAILS=$((FAILS + 1)); }

api_id="$(docker compose -p "$P" ps -q delivery-api)"
proxy_id="$(docker compose -p "$P" ps -q proxy)"
postgres_id="$(docker compose -p "$P" ps -q postgres)"
for id in "$api_id" "$proxy_id" "$postgres_id"; do
  [ -n "$id" ] || { echo "STOP: a service is not running; start the stack first" >&2; exit 1; }
done
if [ "$(docker inspect "$api_id" --format '{{.HostConfig.ReadonlyRootfs}}')" != true ]; then
  echo "STOP: the API root filesystem is not read-only; the hardened compose.yaml is not the one running" >&2
  exit 1
fi

echo "== 1. Runtime controls (from docker inspect) =="
for id in "$api_id" "$proxy_id" "$postgres_id"; do
  docker inspect --format 'name={{.Name}} user={{.Config.User}} readonly={{.HostConfig.ReadonlyRootfs}} capdrop={{json .HostConfig.CapDrop}} security={{json .HostConfig.SecurityOpt}} mounts={{json .Mounts}}' "$id"
done | tee "$OUT/runtime-controls.txt"

echo "== 2. API identity =="
docker exec "$api_id" sh -c '
id
grep -E "^(CapEff|NoNewPrivs):" /proc/1/status
stat -c "%u:%g %a %n" "$1"
if test -r "$1"; then echo "secret file readable by the API process"; else echo "secret file NOT readable by the API process"; fi
' sh "$SECRET_FILE" 2>&1 | tee "$OUT/api-identity.txt"
grep -qE 'CapEff:[[:space:]]+0000000000000000' "$OUT/api-identity.txt" && ok "API has no effective capability" || bad "API has effective capabilities"
grep -qE 'NoNewPrivs:[[:space:]]+1' "$OUT/api-identity.txt" && ok "API has NoNewPrivs=1" || bad "API can gain privileges"
grep -q 'secret file readable by the API process' "$OUT/api-identity.txt" && ok "API can read the secret file (it needs it)" || bad "API cannot read the secret file"

echo "== 3. Proxy identity =="
docker exec "$proxy_id" sh -c '
id
grep -E "^(CapEff|NoNewPrivs):" /proc/1/status
if test -e "$1"; then echo "secret file visible in the proxy (unexpected)"; else echo "secret file not present in the proxy"; fi
' sh "$SECRET_FILE" 2>&1 | tee "$OUT/proxy-identity.txt"
grep -qE 'CapEff:[[:space:]]+0000000000000000' "$OUT/proxy-identity.txt" && ok "proxy has no effective capability" || bad "proxy has effective capabilities"
grep -qE 'NoNewPrivs:[[:space:]]+1' "$OUT/proxy-identity.txt" && ok "proxy has NoNewPrivs=1" || bad "proxy can gain privileges"
grep -q 'secret file not present in the proxy' "$OUT/proxy-identity.txt" && ok "proxy cannot see the secret file" || bad "proxy can see the secret file"

echo "== 4. PostgreSQL steady-state process =="
docker top "$postgres_id" -eo user,pid,ppid,args | tee "$OUT/postgres-process.txt"
docker exec "$postgres_id" sh -c '
for p in /proc/[0-9]*; do
  printf "%s pid=%s %s\n" "$(cat "$p/comm" 2>/dev/null)" "${p#/proc/}" "$(grep -m1 "^Uid:" "$p/status" 2>/dev/null | tr -s "[:space:]" " ")"
done | head -n 12
if touch /var/lib/postgresql/data/.td05-probe 2>/dev/null; then rm -f /var/lib/postgresql/data/.td05-probe; echo "data path writable by the server user"; else echo "data path NOT writable by the server user"; fi
' 2>&1 | tee "$OUT/postgres-identity.txt"
if grep -E '^postgres pid=1 ' "$OUT/postgres-identity.txt" | grep -qE 'Uid: 0 '; then bad "PostgreSQL main process runs as root"; else ok "PostgreSQL main process does not run as root"; fi
grep -q 'data path writable by the server user' "$OUT/postgres-identity.txt" && ok "PostgreSQL data path is writable by its non-root user" || bad "PostgreSQL data path is not writable"

echo "== 5. Denied actions (root, one-off diagnostic) =="
denied_write() {   # usage: denied_write <container id> <path> <output file> <label>
  local id="$1" path="$2" file="$3" label="$4" st
  docker exec --user 0 "$id" sh -c 'touch "$1"' sh "$path" > "$file" 2>&1
  st=$?
  printf 'exit_code=%s\n' "$st" >> "$file"
  if [ "$st" -ne 0 ] && grep -qi 'read-only file system' "$file"; then
    ok "$label: refused with a read-only file system error (exit $st)"
  elif [ "$st" -ne 0 ]; then
    bad "$label: refused but NOT for the read-only reason, inconclusive: $(head -n 1 "$file")"
  else
    bad "$label: the write SUCCEEDED"
    docker exec --user 0 "$id" rm -f "$path"
  fi
}
denied_write "$api_id" /app/td05-denied "$OUT/root-write-denied.txt" "API root writing to /app"
denied_write "$proxy_id" /etc/nginx/td05-denied "$OUT/proxy-root-write-denied.txt" "proxy root writing to /etc/nginx"
denied_write "$api_id" /run/secrets/td05-denied "$OUT/secret-mount-write-denied.txt" "API root writing to the secret mount"
cat "$OUT/root-write-denied.txt"

echo "== 6. Allowed behaviour still works =="
bash scripts/smoke.sh 2>&1 | tee "$OUT/allowed-after-denial.txt"
smoke_status=${PIPESTATUS[0]}
if [ "$smoke_status" -eq 0 ]; then ok "smoke check passes after the denied actions"; else bad "smoke check failed (exit $smoke_status)"; fi

echo "== 7. Secret value absent from local evidence =="
secret_vol="$(docker inspect "$api_id" --format '{{range .Mounts}}{{if eq .Destination "/run/secrets"}}{{.Name}}{{end}}{{end}}')"
api_gid="$(docker exec "$api_id" id -g)"
echo "secret volume: $secret_vol, permitted group: $api_gid"
docker run --rm --platform "$COURSE_IMAGE_PLATFORM" --network none --read-only \
  --user "$(id -u):$(id -g)" --group-add "$api_gid" --cap-drop ALL \
  --mount "type=volume,source=$secret_vol,target=/run/secrets,readonly" \
  --mount "type=bind,source=$PWD/evidence,target=/evidence,readonly" \
  "$PYTHON_IMAGE" python -c '
from pathlib import Path
secret = Path("/run/secrets/postgres_password").read_bytes().strip()
if not secret:
    raise SystemExit("STOP: protected password file is empty")
leaks = [str(p.relative_to("/evidence")) for p in Path("/evidence").rglob("*")
         if p.is_file() and secret in p.read_bytes()]
if leaks:
    print("STOP: remove the password from these evidence files:", *leaks, sep="\n")
    raise SystemExit(1)
print("PASS: the current password value was not found in local evidence files")
' 2>&1 | tee "$OUT/secret-evidence-scan.txt"
grep -q '^PASS: the current password value' "$OUT/secret-evidence-scan.txt" && ok "secret scan of evidence/ passed" || bad "secret scan of evidence/ did not pass"

echo "== Summary: $FAILS failed check(s) =="
