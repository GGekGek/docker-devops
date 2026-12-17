#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# --- Parametres a verifier ---
SQL_FILE="${SQL_FILE:-./db/init/001-schema.sql}"        # chemin du fichier SQL fourni
DB_NAME=delivery                           # a aligner avec le SQL et app/config.py
DB_USER=delivery
PGDATA_MOUNT=/var/lib/postgresql/data      # voir Config.Volumes de l image
PG_MEM=512m;  PG_CPUS=1.0; PG_PIDS=200
API_MEM=256m; API_CPUS=0.5; API_PIDS=100

# --- Environnement et digest ---
. scripts/course-env.sh
. ./release.env
case "${DELIVERY_API_IMAGE:-}" in
  ghcr.io/*@sha256:*) ;;
  *) echo "STOP: release.env sans digest de registre" >&2; exit 1 ;;
esac
docker image inspect "$DELIVERY_API_IMAGE" >/dev/null
: "${POSTGRES_IMAGE:?POSTGRES_IMAGE absente de course-env.sh}"

NET=td03-private
DATA_VOL=td03-postgres-data
SECRET_VOL=td03-postgres-secret
LABELS="--label course.lab=TD03 --label course.environment=course-lab"
mkdir -p evidence/TD03

# --- Prerequis : objets crees par td03-prepare.sh ---
docker network inspect "$NET" >/dev/null
docker volume inspect "$DATA_VOL" "$SECRET_VOL" >/dev/null
test -f "$SQL_FILE" || { echo "STOP: fichier SQL introuvable: $SQL_FILE" >&2; exit 1; }
SQL_ABS="$(realpath "$SQL_FILE")"

# --- Nettoyage des anciens conteneurs TD03 (jamais ceux des autres) ---
for c in td03-delivery-api td03-postgres; do
  if docker inspect "$c" >/dev/null 2>&1; then
    owner="$(docker inspect "$c" --format '{{index .Config.Labels "course.lab"}}')"
    if [ "$owner" != "TD03" ]; then
      echo "STOP: le conteneur $c existe mais ne porte pas course.lab=TD03" >&2
      exit 1
    fi
    docker rm -f "$c" >/dev/null
    echo "ancien conteneur $c supprime"
  fi
done

# --- PostgreSQL ---
docker run -d --name td03-postgres \
  --network "$NET" --network-alias postgres $LABELS \
  --memory "$PG_MEM" --memory-swap "$PG_MEM" --cpus "$PG_CPUS" --pids-limit "$PG_PIDS" \
  -v "$DATA_VOL":"$PGDATA_MOUNT" \
  -v "$SQL_ABS":/docker-entrypoint-initdb.d/01-init.sql:ro \
  -v "$SECRET_VOL":/run/secrets:ro \
  -e POSTGRES_USER="$DB_USER" -e POSTGRES_DB="$DB_NAME" \
  -e POSTGRES_PASSWORD_FILE=/run/secrets/postgres_password \
  "$POSTGRES_IMAGE" >/dev/null
echo "postgres demarre, attente de la disponibilite..."

ready=0
for i in $(seq 1 60); do
  [ "$(docker inspect -f '{{.State.Running}}' td03-postgres)" = true ] || break
  # -h 127.0.0.1 : le serveur temporaire d initialisation n ecoute pas en TCP
  if docker exec td03-postgres pg_isready -q -h 127.0.0.1 -p 5432 -U "$DB_USER" -d "$DB_NAME"; then
    ready=1; break
  fi
  sleep 2
done
if [ "$ready" != 1 ]; then
  echo "STOP: PostgreSQL pas pret" >&2
  docker logs --tail 30 td03-postgres >&2
  exit 1
fi
echo "postgres pret"
docker logs td03-postgres 2>&1 | grep -E 'initdb.d|ready to accept|Skipping initialization' \
  | tee evidence/TD03/postgres-init.txt || true

# --- API ---
API_ENV=(
  -e POSTGRES_HOST=postgres
  -e POSTGRES_PORT=5432
  -e POSTGRES_DB="$DB_NAME"
  -e POSTGRES_USER="$DB_USER"
  -e POSTGRES_PASSWORD_FILE=/run/secrets/postgres_password
)
docker run -d --name td03-delivery-api \
  --network "$NET" --network-alias delivery-api $LABELS \
  --memory "$API_MEM" --memory-swap "$API_MEM" --cpus "$API_CPUS" --pids-limit "$API_PIDS" \
  -v "$SECRET_VOL":/run/secrets:ro \
  "${API_ENV[@]}" \
  "$DELIVERY_API_IMAGE" >/dev/null
echo "api demarree, attente du healthcheck..."

st=starting
for i in $(seq 1 45); do
  [ "$(docker inspect -f '{{.State.Running}}' td03-delivery-api)" = true ] || break
  st="$(docker inspect -f '{{.State.Health.Status}}' td03-delivery-api)"
  [ "$st" = healthy ] && break
  sleep 2
done
if [ "$st" != healthy ]; then
  echo "STOP: API non healthy (etat: $st)" >&2
  docker logs --tail 30 td03-delivery-api >&2
  exit 1
fi
echo "api healthy"

# --- Pair temporaire sur le meme reseau ---
{
  echo "== DNS et port PostgreSQL depuis un pair =="
  docker run --rm --network "$NET" $LABELS --entrypoint pg_isready "$POSTGRES_IMAGE" -h postgres -p 5432
  echo "== Requetes HTTP vers delivery-api:8000 =="
  docker run --rm --network "$NET" $LABELS --user 10001:10001 --entrypoint python "$DELIVERY_API_IMAGE" -c '
import urllib.request, urllib.error
for ep in ("healthz", "version", "readyz"):
    url = "http://delivery-api:8000/" + ep
    try:
        r = urllib.request.urlopen(url, timeout=5)
        code, body = r.status, r.read().decode()
    except urllib.error.HTTPError as e:
        code, body = e.code, e.read().decode()
    print("GET /%s -> HTTP %s %s" % (ep, code, body))
'
} 2>&1 | tee evidence/TD03/peer-checks.txt

# --- Ports, limites, montages ---
for c in td03-postgres td03-delivery-api; do
  if [ -n "$(docker port "$c")" ]; then
    echo "ERREUR: $c publie un port sur l hote" >&2
    exit 1
  fi
done
{
  for c in td03-postgres td03-delivery-api; do
    docker inspect "$c" --format '{{.Name}} NetworkSettings.Ports={{json .NetworkSettings.Ports}} HostConfig.PortBindings={{json .HostConfig.PortBindings}}'
  done
} | tee evidence/TD03/ports.txt
{
  for c in td03-postgres td03-delivery-api; do
    docker inspect "$c" --format '{{.Name}} user={{.Config.User}} mem={{.HostConfig.Memory}} swap={{.HostConfig.MemorySwap}} nanocpus={{.HostConfig.NanoCpus}} pids={{.HostConfig.PidsLimit}}'
    docker inspect "$c" --format '{{range .Mounts}}  {{.Type}} {{.Name}} -> {{.Destination}} rw={{.RW}}{{"\n"}}{{end}}'
  done
} | tee evidence/TD03/limits-mounts.txt
echo "termine : les deux services tournent sans port publie"
