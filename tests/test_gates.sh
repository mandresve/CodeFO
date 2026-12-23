#!/bin/sh
# The ready-made gates (templates/gates) and the ledger report. A throwaway HOME; the tools of each stack are fakes that write down
# how they were called, and a stack whose real tools are on the PATH is also run for real, without a network.
#   sh tests/test_gates.sh
set -u
CFO_HOME=$(cd "$(dirname "$0")/.." && pwd)
CFO="$CFO_HOME/bin/cfo"
T=$(cd "$(mktemp -d "${TMPDIR:-/tmp}/cfo-gates.XXXXXX")" && pwd -P)
trap 'rm -rf "$T"' EXIT
REAL_PATH=$PATH; REAL_HOME=$HOME
unset LC_ALL LC_MESSAGES LANG; export CFO_NO_MODEL=1   # a real GPU and its model are not for the tests
export CFO_NO_DEPS=1   # nothing is installed by the tests
export HOME="$T/home" CODEFO_CONFIG_DIR="$T/home/.config/codefo" GIT_CONFIG_NOSYSTEM=1 CFO_INTERACTIVE=no CFO_TOOLS=''
export PATH="$T/bin:/usr/bin:/bin:/usr/sbin:/sbin" CFO_SYSTEM_BIN=/nonexistent WORK="$T/work" JOBS=2
unset XDG_CACHE_HOME
mkdir -p "$HOME" "$T/bin" "$WORK"; git config --global user.name tester; git config --global user.email tester@example.invalid
pass=0; fail=0
check() { if eval "$2"; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL: $1"; fi; }
new() { mkdir -p "$T/$1"; cd "$T/$1" || exit 1; : > "$T/calls"; }
fake() { for c in "$@"; do printf '#!/bin/sh\necho "%s $*" >> "%s/calls"\n[ "${FAIL_ON:-none}" = none ] || case "%s $*" in *"$FAIL_ON"*) exit 1 ;; esac\n' "$c" "$T" "$c" > "$T/bin/$c"; chmod +x "$T/bin/$c"; done; }
start() { "$CFO" init --yes 2>&1; : > "$T/calls"; }   # init asks the programs for their version
gate() { sh .codefo/check.sh >"$T/out" 2>&1; }

# ---- init finds the stack and puts its gate in the project ----
new mk; printf 'test:\n\t@echo tested >> "%s/calls"\nlint:\n\t@echo linted $(JOBS) >> "%s/calls"\n' "$T" "$T" > Makefile
out=$(start)
check "init finds the stack, says what the gate does and sets TEST" 'printf "%s" "$out" | grep -q "the gate for make is in .codefo/check.sh: .make lint" && grep -q "^TEST=.sh .codefo/check.sh.$" .codefo/config && git ls-files | grep -qx .codefo/check.sh'
check "make: lint, then test, with JOBS" 'gate && [ "$(tr "\n" , < "$T/calls")" = "linted 2,tested," ]'
new given; echo 'test:' > Makefile; "$CFO" init --yes --test 'make mine' >/dev/null 2>&1
check "--test wins" 'grep -q "^TEST=.make mine.$" .codefo/config && [ ! -e .codefo/check.sh ]'
check "gate --use changes it later" '"$CFO" gate --use make >/dev/null && grep -q "^TEST=.sh .codefo/check.sh.$" .codefo/config'
check "but not over a gate somebody changed, nor with an unknown one" 'echo "# mine" >> .codefo/check.sh; ! "$CFO" gate --use make >/dev/null 2>&1 && tail -1 .codefo/check.sh | grep -q mine && ! "$CFO" gate --use cobol >/dev/null 2>&1 && ! "$CFO" gate --use ../gate >/dev/null 2>&1'

fake npm pnpm yarn; printf '#!/bin/sh\nexec "%s" "$@"\n' "$(PATH=$REAL_PATH; command -v node || echo /nonexistent)" > "$T/bin/node"; chmod +x "$T/bin/node"
new js; echo '{"scripts":{"test":"x","lint":"y","typecheck":"z"}}' > package.json; echo '{}' > package-lock.json; echo node_modules/ > .gitignore; start >/dev/null
if node --version >/dev/null 2>&1; then
  check "npm: installs, then lint, types and test" 'gate && [ "$(tr "\n" , < "$T/calls")" = "npm ci --silent --no-audit --no-fund,npm run lint,npm run typecheck,npm run test," ]'
  check "and installs again only when the lock changes" ': > "$T/calls"; gate; ! grep -q "npm ci" "$T/calls" && touch -t 203001010000 package-lock.json && gate && grep -q "npm ci" "$T/calls"'
  check "a lint that fails stops it" '! FAIL_ON="run lint" gate && [ "$(tail -1 "$T/calls")" = "npm run lint" ]'
  new js2; echo '{"scripts":{"test":"x"}}' > package.json; : > pnpm-lock.yaml; start >/dev/null
  check "pnpm when it wrote the lock, and no script that is not there" 'gate && [ "$(tr "\n" , < "$T/calls")" = "pnpm install --frozen-lockfile --silent,pnpm run test," ]'
else echo "not run: npm (no node here)"; fi

fake cargo
new rs; echo '[package]' > Cargo.toml; start >/dev/null
check "cargo: only the tests when the project sets no rules" 'gate && [ "$(cat "$T/calls")" = "cargo test --quiet --workspace" ]'
printf '[lints.rust]\n' >> Cargo.toml; : > rustfmt.toml
check "and format and clippy when it does" ': > "$T/calls"; gate && [ "$(cut -d" " -f2 "$T/calls" | tr "\n" ,)" = "fmt,clippy,test," ]'

# ---- pytest: a stand-in for pip and pytest inside a real environment ----
cat > "$T/bin/python3" <<E2
#!/bin/sh
echo "python3 \$*" >> "$T/calls"
case "\$1 \${2:-}" in "--version "*) echo Python 3.12.0 ;;
  "-m venv") mkdir -p "\$3/bin"; sleep 1; cp "\$0" "\$3/bin/python" ;;
  "-c import xdist"|"-c import ruff"|"-c import mypy") exit 1 ;;
  "-m pytest") echo "ran by \$0" ;; esac
E2
chmod +x "$T/bin/python3"
new py; echo pytest > requirements.txt; echo x > requirements-dev.txt; start >/dev/null
check "pytest: every requirements file goes to an environment outside the project" 'gate && grep -q -- "-r requirements-dev.txt -r requirements.txt" "$T/calls" && grep -q "ran by $HOME/.cache/codefo/venv-" "$T/out" && [ -z "$(git status --porcelain)" ]'
check "used again while they do not change" ': > "$T/calls"; gate && ! grep -q "pip install" "$T/calls"'
echo more >> requirements.txt; : > "$T/calls"
(sh .codefo/check.sh >"$T/a" 2>&1; echo $? >"$T/a.rc") & (sh .codefo/check.sh >"$T/b" 2>&1; echo $? >"$T/b.rc") & wait
check "two tasks at once make it only once" '[ "$(cat "$T/a.rc" "$T/b.rc" | tr "\n" ,)" = 0,0, ] && [ "$(grep -c "pip install" "$T/calls")" = 1 ] && [ -z "$(ls -d "$HOME/.cache/codefo/"*.lock 2>/dev/null)" ]'
mkdir -p .venv/bin; cp "$T/bin/python3" .venv/bin/python
check "the project's own .venv wins" 'gate && grep -q "ran by .*/py/.venv/bin/python\|ran by .venv" "$T/out"'
rm "$T/bin/python3"

# ---- cmake, for real when it is here ----
new cm; printf 'cmake_minimum_required(VERSION 3.16)\nproject(x CXX)\nenable_testing()\nadd_executable(t t.cpp)\nadd_test(NAME t COMMAND t)\n' > CMakeLists.txt; echo 'int main() { return 0; }' > t.cpp
start >/dev/null
check "cmake is found by its tests" 'grep -q "gate for CMake" .codefo/check.sh'
if (PATH=$REAL_PATH; command -v cmake) >/dev/null; then
  cgate() { PATH=$REAL_PATH HOME=$REAL_HOME sh .codefo/check.sh >"$T/out" 2>&1; }
  check "cmake: builds outside the project and runs ctest" 'cgate && grep -q "100% tests passed" "$T/out" && [ -z "$(git status --porcelain)" ]'
  sleep 1   # the make of macOS sees changes by whole seconds
  echo 'int main() { return 1; }' > t.cpp; check "a test that fails is a failure" '! cgate'
  sed -i.bak /add_test/d CMakeLists.txt; sleep 1; echo 'int main() { return 0; }' > t.cpp; check "and so is having no tests" '! cgate'
else echo "not run: cmake (not here)"; fi

# ---- the ledger report ----
L="$CODEFO_CONFIG_DIR/ledger.tsv"; cd "$T/mk" || exit 1
check "without a ledger it says so" '"$CFO" ledger report | grep -q "no tasks yet"'
row() { printf '%s\t%s\t%s\t%s\t%s\n' "$@" >> "$L"; }
row 2026-12-14T10:00:00 mk a started 'local@s, 50 spec lines, model llama/big'
row 2026-12-14T10:20:00 mk a finished 'local@s, exit 0, 20 min,  3 files changed, 200 insertions(+), 5 deletions(-)'
row 2026-12-14T11:00:00 mk a rated 'local@s, good, small, code'
row 2026-12-20T10:00:00 mk b started 'local@s, 50 spec lines, effort low, model llama/big'
row 2026-12-20T10:10:00 mk b finished 'local@s, exit 1, 10 min, '
row 2026-12-20T11:00:00 mk b started 'local@s, 50 spec lines, model llama/big'
row 2026-12-20T11:40:00 mk b finished 'local@s, exit 0, 40 min,  1 file changed, 100 insertions(+)'
row 2026-12-20T12:00:00 mk b rated 'local@s, bad, small, code'; row 2026-12-20T12:01:00 mk b rated 'local@s, fixed, small, code'
row 2026-12-21T10:00:00 mk c started 'local@s, 20 spec lines, model llama/new'; row 2026-12-21T10:30:00 mk c finished 'local@s, exit 97, 30 min, nothing delivered'
row 2026-12-21T10:30:00 other z finished 'old@s, exit 0, 5 min,  1 file changed, 10 insertions(+)'
"$CFO" ledger report > "$T/r"
check "a task: its last time and size, its tries, and the last verdict" 'grep -qE "^  b +llama/big +40 +1 +100 +0 +2  fixed$" "$T/r" && grep -qE "^  c .* failed$" "$T/r"'
check "a model: how many ended well, the averages, and code for each line of spec" 'grep -qE "^  llama/big +2 +100% +30 +150 +5.0 +3.0  1 1 0$" "$T/r"'
check "a lane that changed its model counts as two" 'grep -qE "^  llama/new +1 +0% +30 +- " "$T/r"'
check "week by week, from Monday to Sunday" 'grep -c "from 2026-12-1[0-9]" "$T/r" | grep -qx 0 || { "$CFO" ledger report --all >/dev/null; grep -qE "from 2026-12-14 +2 +100% +30 min +150 lines +50%" "$T/r"; }'
check "only this project, unless --all" '! grep -q "old" "$T/r" && "$CFO" ledger report --all | grep -q "other/z"'
check "--since and --tasks" '"$CFO" ledger report --since 2026-12-21 --tasks 0 >"$T/r2" && grep -q "llama/new" "$T/r2" && ! grep -q "llama/big\|^tasks" "$T/r2" && ! "$CFO" ledger report --since yesterday >/dev/null 2>&1'
check "the plain ledger is as before" '[ "$("$CFO" ledger 2 | wc -l | tr -d " ")" = 2 ]'

echo "cfo gates tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
