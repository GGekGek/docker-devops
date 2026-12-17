#!/usr/bin/env bash
# Usage: bash scripts/td05-reach-check.sh os <debian-package>
#        bash scripts/td05-reach-check.sh python <distribution>
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
set -a; . scripts/course-env.sh; . ./release.env; set +a
kind="${1:-}"
name="${2:-}"
if [ -z "$kind" ] || [ -z "$name" ]; then echo "usage: $0 os|python <name>" >&2; exit 2; fi
api_id="$(docker compose -p docker-delivery ps -q delivery-api)"
if [ -z "$api_id" ]; then echo "STOP: the API is not running" >&2; exit 1; fi
case "$kind" in
  os)
    docker exec "$api_id" sh -c '
      if ! dpkg -s "$1" 2>/dev/null | grep -E "^(Package|Version):"; then echo "$1 is not a dpkg package in this image"; exit 0; fi
      dpkg -L "$1" | while read -r f; do [ -f "$f" ] && readlink -f "$f"; done | sort -u > /tmp/pkgfiles
      { cat /proc/[0-9]*/maps 2>/dev/null | grep -o "/[^ ]*"; for p in /proc/[0-9]*; do readlink "$p/exe" 2>/dev/null; done; } | sort -u > /tmp/loaded
      echo "files owned by the package: $(wc -l < /tmp/pkgfiles)"
      echo "mapped or executed by a running process:"
      grep -Fxf /tmp/loaded /tmp/pkgfiles || echo "  none"
      rm -f /tmp/pkgfiles /tmp/loaded
    ' sh "$name"
    ;;
  python)
    docker exec "$api_id" python -c '
import importlib.metadata as m
import sys

dist = sys.argv[1]


def norm(s):
    return s.lower().replace("_", "-")


print("distribution:", dist, "version:", m.version(dist))
import wsgi  # loads the application like a worker does
mods = sorted(mod for mod, ds in m.packages_distributions().items() if any(norm(d) == norm(dist) for d in ds))
loaded = sorted(x for x in sys.modules if x.split(".")[0] in mods)
print("top-level modules:", mods)
print("modules imported when the application loads:", len(loaded), loaded[:10])
' "$name"
    ;;
  *) echo "usage: $0 os|python <name>" >&2; exit 2 ;;
esac
