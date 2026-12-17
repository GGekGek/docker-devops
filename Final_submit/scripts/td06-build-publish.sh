#!/usr/bin/env bash
# Usage: bash scripts/with-ghcr-login.sh bash scripts/td06-build-publish.sh <name> <app-version>
# Builds the API image from the CURRENT full Git SHA, publishes it, resolves its registry digest,
# pulls it back by digest and records it in evidence/TD06/<name>-image.env. It does not touch
# release.env or the running stack: deploy.sh only ever pulls.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
set -a; . scripts/course-env.sh; . ./release.env; set +a
. scripts/lib-deploy.sh

NAME="${1:?name required, for example p2 or candidate}"
APP_VERSION="${2:?app version required, for example 0.3.0}"
SOURCE_URL="${SOURCE_URL:-https://github.com/GGekGek/docker-devops}"
OUT=evidence/TD06
mkdir -p "$OUT"

if [ -n "$(git status --porcelain -- Dockerfile .dockerignore requirements.txt wsgi.py app)" ]; then
  die "uncommitted or untracked files among the image inputs; commit them first"
fi
sha="$(git rev-parse HEAD)"
is_full_sha "$sha" || die "HEAD is not a full 40-hex SHA"
repo="${DELIVERY_API_IMAGE%@*}"
tag="$repo:$sha"
echo "building $tag (version $APP_VERSION)"

docker build --platform "$COURSE_IMAGE_PLATFORM" --progress=plain \
  --build-arg "PYTHON_IMAGE=$PYTHON_IMAGE" --build-arg "GIT_SHA=$sha" \
  --build-arg "APP_VERSION=$APP_VERSION" --build-arg "SOURCE_URL=$SOURCE_URL" \
  --tag "$tag" . 2>&1 | tee "$OUT/$NAME-build.txt"

env_json="$(docker image inspect "$tag" --format '{{json .Config.Env}}')"
printf '%s' "$env_json" | grep -q "\"GIT_SHA=$sha\"" || die "the image environment lacks GIT_SHA=$sha"
printf '%s' "$env_json" | grep -q "\"APP_VERSION=$APP_VERSION\"" || die "the image environment lacks APP_VERSION=$APP_VERSION"
[ "$(image_revision "$tag")" = "$sha" ] || die "the OCI revision label differs from HEAD"
echo "local identity OK: environment and label carry $sha"

docker push "$tag" 2>&1 | tee "$OUT/$NAME-push.txt"
digest="$(sed -n 's/.*digest: \(sha256:[0-9a-f]\{64\}\).*/\1/p' "$OUT/$NAME-push.txt" | tail -n 1)"
[ -n "$digest" ] || die "could not read the pushed digest from the push output"
ref="$repo@$digest"
is_immutable_ref "$ref" || die "not an immutable lowercase GHCR reference: $ref"

docker pull --platform "$COURSE_IMAGE_PLATFORM" "$ref" 2>&1 | tee "$OUT/$NAME-pull-digest.txt"
docker image inspect "$ref" --format '{{json .RepoDigests}}' | grep -q "$digest" || die "the pulled image does not report the digest"
[ "$(image_revision "$ref")" = "$sha" ] || die "the revision label differs after pulling by digest"

printf 'IMAGE=%s\nREVISION=%s\nAPP_VERSION=%s\nPUBLISHED_AT_UTC=%s\n' "$ref" "$sha" "$APP_VERSION" "$(date -u +%FT%TZ)" > "$OUT/$NAME-image.env"
cat "$OUT/$NAME-image.env"
