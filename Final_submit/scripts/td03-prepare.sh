#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# --- 0. Environnement et digest ---
. scripts/course-env.sh
. ./release.env
case "${DELIVERY_API_IMAGE:-}" in
  ghcr.io/*@sha256:*) ;;
  *) echo "Stop: release.env ne contient pas de digest de registre" >&2; exit 1 ;;
esac
docker image inspect "$DELIVERY_API_IMAGE" >/dev/null
: "${POSTGRES_IMAGE:?POSTGRES_IMAGE absente de course-env.sh}"

NET=td03-private
DATA_VOL=td03-postgres-data
SECRET_VOL=td03-postgres-secret
LABELS="--label course.lab=TD03 --label course.environment=course-lab"

# --- 1. Objets étiquetés, avec contrôle de propriété ---
ensure() {
  local kind="$1" name="$2"
  shift 2
  if ! docker "$kind" inspect "$name" >/dev/null 2>&1; then
    docker "$kind" create "$@" $LABELS "$name" >/dev/null
    echo "$kind $name : créé"
    return 0
  fi
  local lab="" envlab=""
  lab="$(docker "$kind" inspect "$name" --format '{{index .Labels "course.lab"}}')"
  envlab="$(docker "$kind" inspect "$name" --format '{{index .Labels "course.environment"}}')"
  if [ "$lab" = "TD03" ] && [ "$envlab" = "course-lab" ]; then
    echo "$kind $name : déjà créé par toi, réutilisé"
    return 0
  fi
  echo "STOP: $kind $name existe mais n'est pas à toi (course.lab=$lab, course.environment=$envlab)" >&2
  exit 1
}
ensure network "$NET" --driver bridge
ensure volume "$DATA_VOL"
ensure volume "$SECRET_VOL"

# --- 2. Mot de passe aléatoire dans un fichier hôte ignoré ---
mkdir -p .secrets
chmod 700 .secrets
for f in .gitignore .dockerignore; do
  grep -qxF '.secrets/' "$f" 2>/dev/null || echo '.secrets/' >> "$f"
done
if ! git check-ignore -q .secrets/postgres_password; then
  echo "Stop: .secrets/ n'est pas ignoré par Git" >&2
  exit 1
fi
if [ -e .secrets/postgres_password ]; then
  echo "fichier secret déjà présent : conservé, pas de régénération"
else
  ( umask 077; openssl rand -hex 32 | tr -d '\n' > .secrets/postgres_password )
fi
chmod 600 .secrets/postgres_password

# --- 3. UID/GID à utiliser ---
PG_IDS="$(docker run --rm --entrypoint sh "$POSTGRES_IMAGE" -c 'echo "$(id -u postgres) $(id -g postgres)"')"
read -r PG_UID PG_GID <<< "$PG_IDS"
API_GID="$(docker run --rm --entrypoint id "$DELIVERY_API_IMAGE" -g)"
echo "postgres=$PG_UID:$PG_GID groupe de l'API=$API_GID"

# --- 4. Copie dans le volume Docker, sans afficher la valeur ---
docker run --rm --user 0:0 $LABELS \
  -v "$PWD/.secrets/postgres_password:/in/postgres_password:ro" \
  -v "$SECRET_VOL":/secrets \
  --entrypoint sh "$POSTGRES_IMAGE" -c 'set -eu; chown "$1:$2" /secrets; chmod 0750 /secrets; install -o "$1" -g "$2" -m 0440 /in/postgres_password /secrets/postgres_password' sh "$PG_UID" "$API_GID"
echo "secret copié dans le volume $SECRET_VOL"
