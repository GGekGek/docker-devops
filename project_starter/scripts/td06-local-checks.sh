#!/usr/bin/env bash
# Run: bash scripts/td06-local-checks.sh 2>&1 | tee evidence/TD06/local-checks.txt
# The dependency lock targets Python 3.12 (the course image). The host python may be older, so
# the tests run inside the pinned PYTHON_IMAGE instead of a host virtual environment.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
set -a; . scripts/course-env.sh; . ./release.env; set +a
for ignore in '.pytest_cache/' '__pycache__/'; do
  grep -qxF "$ignore" .gitignore 2>/dev/null || echo "$ignore" >> .gitignore
done

for f in scripts/*.sh; do bash -n "$f"; done
echo "shell syntax OK"

docker run --rm --platform "$COURSE_IMAGE_PLATFORM" --user "$(id -u):$(id -g)" \
  -e HOME=/tmp -e PIP_DISABLE_PIP_VERSION_CHECK=1 \
  --mount "type=bind,source=$PWD,target=/work" --workdir /work \
  "$PYTHON_IMAGE" bash -c '
    set -euo pipefail
    python --version
    python -m venv /tmp/venv
    /tmp/venv/bin/python -m pip install --require-hashes --requirement requirements-dev.txt
    /tmp/venv/bin/python -m compileall -q app tests
    /tmp/venv/bin/python -m pytest -q
  '

docker compose --env-file .env.example -p docker-delivery config --quiet
python3 scripts/render_workflow.py --check
root="$(git rev-parse --show-toplevel)"
docker compose -p docker-delivery config --format json > /tmp/td06-compose.json
python3 scripts/validate_delivery_policy.py workflow "$root/.github/workflows/container-delivery.yml"
python3 scripts/validate_delivery_policy.py compose /tmp/td06-compose.json
python3 scripts/validate_delivery_policy.py dockerfile Dockerfile
git diff --check
echo "LOCAL CHECKS PASSED"
