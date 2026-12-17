#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
PHASE="${1:-}"

DB_NAME=delivery
DB_USER=delivery
SQL_INSERT="INSERT INTO items (name) VALUES ('@MARKER@');"
SQL_SELECT="SELECT id, name, created_at FROM items WHERE name = '@MARKER@';"
API_CREATE_PATH="/api/items"
API_CREATE_JSON='{"name":"@MARKER@"}'
API_GET_PATH="/api/items/@ID@"
ID_FIELD=id

for v in "$SQL_INSERT" "$SQL_SELECT" "$API_CREATE_PATH" "$API_CREATE_JSON" "$API_GET_PATH"; do
  case "$v" in
    *"<"*) echo "STOP: complete le bloc A COMPLETER" >&2; exit 1 ;;
  esac
done

. scripts/course-env.sh
. ./release.env
NET=td03-private
LABELS="--label course.lab=TD03 --label course.environment=course-lab"
OUT=evidence/TD03/persist
mkdir -p "$OUT"
MARKER=""
ITEM_ID=""

fill() { sed -e "s/@MARKER@/$MARKER/g" -e "s/@ID@/$ITEM_ID/g"; }

sql() {
  docker exec td03-postgres psql -X -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" -c "$1"
}

# usage: peer_http METHOD PATH [JSON]  -> affiche le code HTTP puis le corps
peer_http() {
  docker run --rm --network "$NET" $LABELS --user 10001:10001 \
    --entrypoint python "$DELIVERY_API_IMAGE" -c '
import sys, urllib.request, urllib.error
method, path = sys.argv[1], sys.argv[2]
body = sys.argv[3].encode() if len(sys.argv) > 3 else None
req = urllib.request.Request("http://delivery-api:8000" + path, data=body, method=method)
if body:
    req.add_header("Content-Type", "application/json")
try:
    r = urllib.request.urlopen(req, timeout=5)
    code, text = r.status, r.read().decode()
except urllib.error.HTTPError as e:
    code, text = e.code, e.read().decode()
print(code)
print(text)
' "$@"
}

ids() {
  for c in td03-postgres td03-delivery-api; do
    docker inspect "$c" --format '{{.Name}} {{.Id}}'
  done
}

read_back() {
  ids > "$OUT/$1-container-ids.txt"
  sql "$(printf '%s' "$SQL_SELECT" | fill)" > "$OUT/$1-row.txt"
  peer_http GET "$(printf '%s' "$API_GET_PATH" | fill)" > "$OUT/$1-item.txt"
}

case "$PHASE" in
  before)
    MARKER="td03-persist-$(date +%Y%m%d%H%M%S)"
    printf '%s\n' "$MARKER" > "$OUT/marker.txt"
    sql "$(printf '%s' "$SQL_INSERT" | fill)" | tee "$OUT/insert-result.txt"
    resp="$(peer_http POST "$API_CREATE_PATH" "$(printf '%s' "$API_CREATE_JSON" | fill)")"
    printf '%s\n' "$resp" | tee "$OUT/create-response.txt"
    code="$(printf '%s\n' "$resp" | head -n 1)"
    case "$code" in
      200|201) ;;
      *) echo "STOP: creation refusee (HTTP $code)" >&2; exit 1 ;;
    esac
    ITEM_ID="$(printf '%s\n' "$resp" | tail -n +2 | python3 -c 'import sys, json; print(json.load(sys.stdin)[sys.argv[1]])' "$ID_FIELD")"
    printf '%s\n' "$ITEM_ID" > "$OUT/item-id.txt"
    echo "identifiant de item: $ITEM_ID"
    read_back before
    cp -f evidence/TD03/postgres-init.txt "$OUT/first-start-init.txt" 2>/dev/null || true
    echo "== AVANT =="
    cat "$OUT/before-row.txt" "$OUT/before-item.txt"
    ;;

  remove)
    for c in td03-delivery-api td03-postgres; do
      owner="$(docker inspect "$c" --format '{{index .Config.Labels "course.lab"}}')"
      if [ "$owner" != "TD03" ]; then
        echo "STOP: $c ne porte pas course.lab=TD03" >&2
        exit 1
      fi
    done
    docker stop td03-delivery-api
    docker stop td03-postgres
    docker rm td03-delivery-api td03-postgres
    {
      echo "== conteneurs TD03 restants (aucun attendu) =="
      docker ps -a --filter label=course.lab=TD03 --format '{{.Names}}'
      echo "== volumes conserves =="
      docker volume inspect td03-postgres-data td03-postgres-secret --format '{{.Name}} {{json .Labels}}'
    } | tee "$OUT/after-remove.txt"
    ;;

  after)
    MARKER="$(cat "$OUT/marker.txt")"
    ITEM_ID="$(cat "$OUT/item-id.txt")"
    for c in td03-delivery-api td03-postgres; do
      if docker inspect "$c" >/dev/null 2>&1; then
        echo "STOP: $c existe encore, lance dabord la phase remove" >&2
        exit 1
      fi
    done
    bash scripts/td03-run.sh
    cp -f evidence/TD03/postgres-init.txt "$OUT/second-start-init.txt" 2>/dev/null || true
    read_back after
    {
      echo "== identifiants de conteneurs =="
      while read -r name oldid; do
        newid="$(grep -F "$name " "$OUT/after-container-ids.txt" | cut -d' ' -f2)"
        if [ "$oldid" != "$newid" ]; then
          echo "$name : nouvel identifiant (attendu)"
        else
          echo "$name : MEME identifiant (ERREUR)"
        fi
      done < "$OUT/before-container-ids.txt"
      echo "== ligne SQL avant/apres =="
      if diff -q "$OUT/before-row.txt" "$OUT/after-row.txt" >/dev/null; then echo "identique"; else echo "DIFFERENTE"; fi
      cat "$OUT/after-row.txt"
      echo "== item API avant/apres =="
      if diff -q "$OUT/before-item.txt" "$OUT/after-item.txt" >/dev/null; then echo "identique"; else echo "DIFFERENT"; fi
      cat "$OUT/after-item.txt"
      echo "== initialisation SQL au second demarrage =="
      cat "$OUT/second-start-init.txt"
    } | tee "$OUT/compare.txt"
    ;;

  *)
    echo "usage: bash scripts/td03-persist.sh before|remove|after" >&2
    exit 1
    ;;
esac
