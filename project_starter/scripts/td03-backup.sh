#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# memes valeurs que td03-run.sh
DB_NAME=delivery
DB_USER=delivery
PGDATA_MOUNT=/var/lib/postgresql/data

. scripts/course-env.sh
. ./release.env
: "${POSTGRES_IMAGE:?POSTGRES_IMAGE absente de course-env.sh}"

NET=td03-private
PG=td03-postgres
RESTORE=td03-restore
RESTORE_VOL=td03-restore-data
LABELS="--label course.lab=TD03 --label course.environment=course-lab"
DUMP=backups/td03.dump
OUT=evidence/TD03/backup
FP_SQL="SELECT count(*) || ' ' || coalesce(md5(string_agg(id || '|' || name || '|' || created_at::text, ',' ORDER BY id)), 'vide') FROM items;"
ITEMS_SQL="SELECT id, name, created_at FROM items ORDER BY id;"
mkdir -p backups "$OUT"

fail() {
  echo "ECHEC: $1" >&2
  echo "Dump conserve: $DUMP. Aucun nettoyage effectue (conteneur et volume de restauration conserves pour analyse)." >&2
  exit 1
}

psql_in() {   # usage: psql_in <conteneur> [options psql]
  local c="$1"; shift
  docker exec -e PGTZ=UTC "$c" psql -X -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" "$@"
}

peer_http() {   # usage: peer_http METHOD PATH -> code HTTP puis corps
  docker run --rm --network "$NET" $LABELS --user 10001:10001 \
    --entrypoint python "$DELIVERY_API_IMAGE" -c '
import sys, urllib.request, urllib.error
req = urllib.request.Request("http://delivery-api:8000" + sys.argv[2], method=sys.argv[1])
try:
    r = urllib.request.urlopen(req, timeout=5)
    code, text = r.status, r.read().decode()
except urllib.error.HTTPError as e:
    code, text = e.code, e.read().decode()
print(code)
print(text)
' "$@"
}

# --- 0. Prerequis ---
for f in .gitignore .dockerignore; do
  grep -qxF 'backups/' "$f" 2>/dev/null || echo 'backups/' >> "$f"
done
git check-ignore -q "$DUMP" || fail "backups/ nest pas ignore par Git"
[ "$(docker inspect -f '{{.State.Running}}' "$PG")" = true ] || fail "$PG ne tourne pas"
if docker inspect "$RESTORE" >/dev/null 2>&1 || docker volume inspect "$RESTORE_VOL" >/dev/null 2>&1; then
  fail "$RESTORE ou $RESTORE_VOL existe deja: verifie leurs labels puis supprime-les par leur nom exact"
fi
MARKER="$(cat evidence/TD03/persist/marker.txt)"
ITEM_ID="$(cat evidence/TD03/persist/item-id.txt)"

# --- 1. Etat de la base de travail avant sauvegarde ---
echo "== etat initial de la base de travail =="
psql_in "$PG" -At -c "$FP_SQL" | tee "$OUT/working-before.txt"
docker inspect "$PG" --format '{{.Id}} started={{.State.StartedAt}} restarts={{.RestartCount}}' | tee "$OUT/working-container-before.txt"

# --- 2. pg_dump au format custom ---
echo "== pg_dump =="
rm -f "$DUMP.tmp"
if ! docker exec "$PG" pg_dump -Fc -U "$DB_USER" -d "$DB_NAME" > "$DUMP.tmp"; then
  rm -f "$DUMP.tmp"
  fail "pg_dump a echoue"
fi
mv "$DUMP.tmp" "$DUMP"
chmod 600 "$DUMP"
test -s "$DUMP" || fail "dump vide"
ls -l "$DUMP" | tee "$OUT/dump-size.txt"

# --- 3. Inspection de larchive et somme de controle ---
echo "== pg_restore --list =="
docker exec -i "$PG" pg_restore --list < "$DUMP" > "$OUT/restore-list.txt" || fail "pg_restore --list a echoue"
grep -q "TABLE DATA public items" "$OUT/restore-list.txt" || fail "donnees de la table items absentes de larchive"
grep -E "TABLE|TABLE DATA" "$OUT/restore-list.txt"
sha256sum "$DUMP" | tee "$OUT/td03.dump.sha256"

# --- 4. Conteneur de restauration jetable ---
echo "== conteneur de restauration (sans reseau, sans port) =="
docker volume create $LABELS "$RESTORE_VOL" >/dev/null
docker run -d --name "$RESTORE" --network none $LABELS \
  --memory 512m --memory-swap 512m --cpus 1.0 --pids-limit 200 \
  -v "$RESTORE_VOL":"$PGDATA_MOUNT" \
  -e POSTGRES_USER="$DB_USER" -e POSTGRES_DB="$DB_NAME" \
  -e POSTGRES_HOST_AUTH_METHOD=trust \
  "$POSTGRES_IMAGE" >/dev/null
docker inspect "$RESTORE" --format '{{.Name}} network={{.HostConfig.NetworkMode}} ports={{json .HostConfig.PortBindings}}' | tee "$OUT/restore-isolation.txt"

ready=0
for i in $(seq 1 60); do
  [ "$(docker inspect -f '{{.State.Running}}' "$RESTORE")" = true ] || break
  if docker exec "$RESTORE" pg_isready -q -h 127.0.0.1 -p 5432 -U "$DB_USER" -d "$DB_NAME"; then
    ready=1; break
  fi
  sleep 2
done
[ "$ready" = 1 ] || fail "le conteneur de restauration nest pas pret"

# --- 5. Somme de controle puis restauration ---
echo "== verification de la somme de controle =="
sha256sum -c "$OUT/td03.dump.sha256" || fail "somme de controle differente"
echo "== pg_restore =="
restore_start_ns="$(date +%s%N)"
if ! docker exec -i "$RESTORE" pg_restore --exit-on-error --no-owner --no-privileges \
     -U "$DB_USER" -d "$DB_NAME" < "$DUMP" > "$OUT/pg_restore-output.txt" 2>&1; then
  cat "$OUT/pg_restore-output.txt" >&2
  fail "pg_restore a echoue"
fi
restore_end_ns="$(date +%s%N)"
echo "pg_restore elapsed: $(( (restore_end_ns - restore_start_ns) / 1000000 )) ms" | tee "$OUT/restore-timing.txt"
echo "restauration terminee (sortie de pg_restore dans $OUT/pg_restore-output.txt)"

# --- 6. Comparaison avec la base originale ---
echo "== comparaison restauree / originale =="
psql_in "$PG" -c "$ITEMS_SQL" > "$OUT/original-items.txt"
psql_in "$RESTORE" -c "$ITEMS_SQL" > "$OUT/restored-items.txt"
diff -u "$OUT/original-items.txt" "$OUT/restored-items.txt" || fail "les tables items different"
echo "table items identique (originale et restauree)"
cat "$OUT/restored-items.txt"
grep -q "$MARKER" "$OUT/restored-items.txt" || fail "marque synthetique absente de la base restauree"
psql_in "$PG" -At -c "$FP_SQL" > "$OUT/original-fingerprint.txt"
psql_in "$RESTORE" -At -c "$FP_SQL" > "$OUT/restored-fingerprint.txt"
cmp "$OUT/original-fingerprint.txt" "$OUT/restored-fingerprint.txt" || fail "empreintes differentes"
echo "empreinte (lignes + md5): $(cat "$OUT/restored-fingerprint.txt")"

# l item cree par l API : meme id et meme nom dans la base restauree
resp="$(peer_http GET "/api/items/$ITEM_ID")"
[ "$(printf '%s\n' "$resp" | head -n 1)" = 200 ] || fail "GET /api/items/$ITEM_ID na pas renvoye 200"
api_pair="$(printf '%s\n' "$resp" | tail -n +2 | python3 -c 'import sys, json; d = json.load(sys.stdin); print("%s|%s" % (d["id"], d["name"]))')"
PAIR_SQL="SELECT id || '|' || name FROM items WHERE id = $ITEM_ID;"
db_pair="$(psql_in "$RESTORE" -At -c "$PAIR_SQL")"
echo "item API: $api_pair  |  base restauree: $db_pair" | tee "$OUT/api-item-compare.txt"
[ "$api_pair" = "$db_pair" ] || fail "litem de lAPI differe de la base restauree"

# --- 7. La base de travail est disponible et inchangee ---
echo "== base de travail apres le test =="
docker exec "$PG" pg_isready -h 127.0.0.1 -p 5432 -U "$DB_USER" -d "$DB_NAME" | tee "$OUT/working-ready.txt"
resp="$(peer_http GET /readyz)"
printf '%s\n' "$resp" | tee -a "$OUT/working-ready.txt"
[ "$(printf '%s\n' "$resp" | head -n 1)" = 200 ] || fail "/readyz nest plus en 200"
psql_in "$PG" -At -c "$FP_SQL" > "$OUT/working-after.txt"
cmp "$OUT/working-before.txt" "$OUT/working-after.txt" || fail "la base de travail a change"
docker inspect "$PG" --format '{{.Id}} started={{.State.StartedAt}} restarts={{.RestartCount}}' > "$OUT/working-container-after.txt"
cmp "$OUT/working-container-before.txt" "$OUT/working-container-after.txt" || fail "le conteneur de travail a ete recree ou redemarre"
echo "base de travail disponible et inchangee (meme conteneur, meme empreinte)"

# --- 8. Nettoyage cible, seulement apres succes de tous les controles ---
echo "== nettoyage du conteneur et du volume jetables =="
owner="$(docker inspect "$RESTORE" --format '{{index .Config.Labels "course.lab"}}')"
[ "$owner" = TD03 ] || fail "$RESTORE ne porte pas course.lab=TD03"
vowner="$(docker volume inspect "$RESTORE_VOL" --format '{{index .Labels "course.lab"}}')"
[ "$vowner" = TD03 ] || fail "$RESTORE_VOL ne porte pas course.lab=TD03"
docker rm -f "$RESTORE" >/dev/null
docker volume rm "$RESTORE_VOL" >/dev/null
{
  echo "== conteneurs TD03 =="
  docker ps -a --filter label=course.lab=TD03 --format '{{.Names}}'
  echo "== volumes TD03 =="
  docker volume ls --filter label=course.lab=TD03 --format '{{.Name}}'
} | tee "$OUT/cleanup-state.txt"
echo "TOUS LES CONTROLES SONT PASSES"
