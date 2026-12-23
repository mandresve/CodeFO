#!/bin/sh
# CodeFO gate: what an unattended agent's branch must pass before review. Prints a short summary and ends with
# "GATE: PASS" or "GATE: FAIL". Settings come from .codefo/config (TEST, PROTECTED, MAIN). Logs go to $WORK.
set -u
ROOT=$(git rev-parse --show-toplevel) || exit 1
cd "$ROOT" || exit 1
MAIN=main; TEST=true; PROTECTED='^(AGENTS\.md|CLAUDE\.md|\.codefo/)'
. ./.codefo/config
WORK=${WORK:-${TMPDIR:-/tmp}/codefo-work}; export WORK; mkdir -p "$WORK"
fail=0; say() { printf '%s\n' "$*"; }

branch=$(git rev-parse --abbrev-ref HEAD)
case "$branch" in agent/*) say "branch: $branch" ;; *) say "FAIL branch '$branch' is not agent/<task>"; fail=1 ;; esac
git fetch -q origin "$MAIN" 2>/dev/null || say "warn: cannot fetch origin/$MAIN"
base=$(git merge-base HEAD "origin/$MAIN" 2>/dev/null || echo "")
if [ -z "$base" ]; then say "FAIL no common ancestor with origin/$MAIN"; fail=1
else
  changed=$( { git diff --name-only "$base"; git ls-files --others --exclude-standard; } | sort -u)
  say "changed files: $(printf '%s\n' "$changed" | grep -c .)"
  bad=$(printf '%s\n' "$changed" | grep -E "$PROTECTED" || true)
  [ -z "$bad" ] || { say "FAIL protected paths changed:"; printf '  %s\n' $bad; fail=1; }
  if [ "${CFO_COMMIT:-agent}" = cfo ]; then say "uncommitted changes allowed: CodeFO commits them and runs this gate again"
  else [ -z "$(git status --porcelain --untracked-files=no)" ] || { say "FAIL uncommitted changes"; fail=1; }; fi
fi

# CodeFO's runner, when it started this gate, knows whether this same tree already passed (RESULT_CACHE).
run_test() { if [ -f "${CFO_JOB_SH:-}" ]; then sh "$CFO_JOB_SH" test "$TEST"; else sh -c "$TEST"; fi; }
if run_test > "$WORK/gate-test.log" 2>&1; then
  say "tests: ok"; tail -n 3 "$WORK/gate-test.log" | sed 's/^/  /'
else
  say "FAIL tests (full log: $WORK/gate-test.log):"
  grep -iE 'error|fail|assert' "$WORK/gate-test.log" | head -15 | sed 's/^/  /'
  fail=1
fi
[ "$fail" -eq 0 ] && say "GATE: PASS" || say "GATE: FAIL"
exit "$fail"
