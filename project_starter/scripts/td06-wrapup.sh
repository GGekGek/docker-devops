#!/usr/bin/env bash
# Run: bash scripts/td06-wrapup.sh 2>&1 | tee evidence/TD06/wrapup.txt
# Keeps the rejected-run evidence, writes an honest BLOCKED approval (never overwrites a real one),
# collects reachability facts and lists which evidence files exist. It decides nothing.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
OUT=evidence/TD06
FC="$OUT/first-candidate"
mkdir -p "$FC"

echo "== 1. keep the files of the rejected run =="
for f in ci-run.json ci-watch.txt audit-run.txt gate-summary.txt; do
  if [ -f "$OUT/$f" ]; then cp -f "$OUT/$f" "$FC/"; echo "kept $f"; fi
done
if [ -d "$OUT/ci-artifact" ] && [ ! -d "$FC/ci-artifact" ]; then cp -r "$OUT/ci-artifact" "$FC/"; fi
a="$FC/ci-artifact"
if [ -f "$a/release-source.txt" ] && [ -f "$a/gate-result.txt" ]; then
  {
    echo "# First candidate: rejected by the automated release gate"
    echo
    echo "Facts copied from the CI artifact and the run record (not edited):"
    sed 's/^/- /' "$a/release-source.txt"
    sed 's/^/- /' "$a/gate-result.txt"
    if [ -f "$FC/ci-run.json" ]; then
      python3 -c 'import json; r = json.load(open("evidence/TD06/first-candidate/ci-run.json")); print("- run conclusion:", r["conclusion"], "| head sha:", r["headSha"])'
    fi
    echo
    echo "No person approved this candidate and it was not deployed."
  } > "$FC/RESULT.md"
  echo "wrote $FC/RESULT.md"
else
  echo "MISSING: artifact files in $a, RESULT.md not written"
fi

echo "== 2. approval state =="
if [ -s "$OUT/APPROVAL.md" ]; then
  echo "APPROVAL.md already exists: left untouched"
else
  cat > "$OUT/APPROVAL.md" <<'TXT'
BLOCKED: no authorized reviewer other than the active deployer was available before the deadline.
The release approval gate is therefore not satisfied for any candidate.
Not run because of this: deployment of a candidate digest, the failing-regression demonstration
and the rollback to P.
Automated release gate result for the first candidate: failed (see first-candidate/RESULT.md).
TXT
  echo "wrote $OUT/APPROVAL.md (BLOCKED)"
fi

echo "== 3. reachability facts from the running container =="
if [ -f scripts/td05-reach-check.sh ]; then
  for p in apt libapt-pkg7.0 libpcre2-8-0 libssl3t64 libzstd1 openssl openssl-provider-legacy zlib1g; do
    echo "### $p"
    bash scripts/td05-reach-check.sh os "$p"
  done > "$OUT/reachability.txt" 2>&1
  cat "$OUT/reachability.txt"
else
  echo "MISSING scripts/td05-reach-check.sh: reachability not collected"
fi

echo "== 4. triage file =="
sk="$FC/ci-artifact/TRIAGE.skeleton.md"
if [ ! -f "$OUT/TRIAGE.md" ] && [ -f "$sk" ]; then cp "$sk" "$OUT/TRIAGE.md"; fi
if [ -f "$OUT/TRIAGE.md" ]; then
  echo "placeholders left in TRIAGE.md: $(grep -c '<<' "$OUT/TRIAGE.md")"
else
  echo "MISSING TRIAGE.md"
fi

echo "== 5. which evidence exists =="
for f in previous-release.txt before-smoke.txt before-regression.txt mutable-rejected.txt ref-validation.txt \
         policy-negative.txt release-source.txt identity-state-of-P.txt first-candidate/RESULT.md \
         reachability.txt TRIAGE.md APPROVAL.md; do
  if [ -s "$OUT/$f" ]; then echo "present  $f"; else echo "MISSING  $f"; fi
done
echo "-- identity of P:"
cat "$OUT/identity-state-of-P.txt" 2>/dev/null || echo "(no identity-state-of-P.txt)"

echo "== 6. the password value must not be in the evidence =="
if [ -s .secrets/postgres_password ]; then
  grep -rqF -f "$PWD/.secrets/postgres_password" evidence
  case $? in
    0) echo "LEAK: the secret value appears under evidence/" ;;
    1) echo "evidence clean" ;;
    *) echo "leak check could not run" ;;
  esac
else
  echo "no host secret file: leak check skipped"
fi
echo "== next: fill the <<...>> fields of $OUT/TRIAGE.md, then commit =="
