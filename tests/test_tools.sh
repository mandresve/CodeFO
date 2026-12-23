#!/bin/sh
# Ponytail and Graphify in a project: cfo init, cfo tools, cfo map. Fake claude, python3 and graphify; no network.
#   sh tests/test_tools.sh
set -u
CFO_HOME=$(cd "$(dirname "$0")/.." && pwd)
CFO="$CFO_HOME/bin/cfo"
T=$(cd "$(mktemp -d "${TMPDIR:-/tmp}/cfo-tools.XXXXXX")" && pwd -P)
trap 'rm -rf "$T"' EXIT
unset LC_ALL LC_MESSAGES LANG; export CFO_NO_MODEL=1   # a real GPU and its model are not for the tests
export CFO_NO_DEPS=1   # nothing is installed by the tests
export HOME="$T/home dir" CODEFO_CONFIG_DIR="$T/home dir/.config/codefo" GIT_CONFIG_NOSYSTEM=1 CFO_INTERACTIVE=no
export PATH="$T/bin:/usr/bin:/bin:/usr/sbin:/sbin" CFO_SYSTEM_BIN=/nonexistent
unset CFO_TOOLS CLAUDE_CONFIG_DIR
mkdir -p "$HOME" "$T/bin"; git config --global user.name tester; git config --global user.email tester@example.invalid
pass=0; fail=0
check() { if eval "$2"; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL: $1"; fi; }
new() { mkdir -p "$T/$1"; cd "$T/$1" || exit 1; }

cat > "$T/bin/claude" <<'E2'
#!/bin/sh
echo "$*" >> "$HOME/claude.log"
[ ! -f "$HOME/no-network" ] || exit 1
case "$*" in "plugin install ponytail@ponytail --scope local")
  mkdir -p .claude "$HOME/.claude/plugins"; echo '{ "enabledPlugins": { "ponytail@ponytail": true } }' > .claude/settings.local.json
  echo '"ponytail@ponytail"' > "$HOME/.claude/plugins/installed_plugins.json" ;; esac
E2
# python3 -c (the version check), python3 -m venv DIR, DIR/bin/python -m pip install PACKAGE
cat > "$T/bin/python3" <<'E2'
#!/bin/sh
case "$1 ${2:-}" in
  "-c "*) exit 0 ;;
  "-m venv") mkdir -p "$3/bin"; cp "$0" "$3/bin/python" ;;
  "-m pip") echo "$*" >> "$HOME/pip.log"; [ ! -f "$HOME/no-network" ] || exit 1; cp "$HOME/graphify" "$(dirname "$0")/graphify" ;;
esac
E2
cat > "$HOME/graphify" <<'E2'
#!/bin/sh
echo "$*" >> "$HOME/graphify.log"
case "$1" in
  update) mkdir -p graphify-out/cache; echo c > graphify-out/cache/c; [ -n "$(git ls-files -co --exclude-standard '*.py')" ] || exit 1
    git ls-files -co --exclude-standard '*.py' | xargs cat > graphify-out/graph.json; echo report > graphify-out/GRAPH_REPORT.md ;;
  query) yes "NODE something" | head -2000 ;;
  def) grep -n "def $2" graphify-out/graph.json || exit 4 ;;
esac
E2
for p in python3.14 python3.13 python3.12 python3.11; do cp "$T/bin/python3" "$T/bin/$p"; done
chmod +x "$T/bin/"* "$HOME/graphify"
updates() { grep -c '^update' "$HOME/graphify.log" 2>/dev/null; }

# ---- a new project, from an empty folder ----
new fresh; out=$("$CFO" init --yes 2>&1); rc=$?
check "init turns both on in a new, empty project" '[ $rc = 0 ] && printf "%s" "$out" | grep -q "^ponytail: on" && printf "%s" "$out" | grep -q "^graphify: on"'
check "Ponytail is for this project only" 'grep -q "install ponytail@ponytail --scope local" "$HOME/claude.log" && [ ! -e "$HOME/.claude/settings.json" ]'
check "Graphify is pinned, in CodeFO's own folder" 'grep -Eq "graphifyy==[0-9.]+$" "$HOME/pip.log" && [ -x "$CODEFO_CONFIG_DIR/tools/graphify/bin/graphify" ]'
check "the config says so, and is committed" 'git show HEAD:.codefo/config | grep -q "^TOOLS=.ponytail graphify."'
check "nothing is left uncommitted" '[ -z "$(git status --porcelain)" ]'
check "a map without code says so" '"$CFO" map def hello 2>&1 | grep -q "no code"'

# ---- the map ----
echo 'def hello(): pass' > a.py
check "the map appears with the first code" '"$CFO" map def hello | grep -q "def hello"'
check "it is in the project, without its cache" 'git add -A; [ "$(git diff --cached --name-only | tr "\n" ,)" = "a.py,graphify-out/.gitattributes,graphify-out/.gitignore,graphify-out/.ignore,graphify-out/GRAPH_REPORT.md,graphify-out/graph.json," ]'
check "git diff does not print it" 'git diff --cached | grep -q "^Binary files.*graph.json" && ! git diff --cached -- graphify-out/graph.json | grep -q "def hello"'
"$CFO" map def hello >/dev/null; n=$(updates); git commit -qm code; "$CFO" map def hello >/dev/null
check "a commit alone needs no refresh" '[ "$(updates)" = "$n" ]'; git reset -q --soft HEAD~1; git reset -q; "$CFO" map def hello >/dev/null
n=$(updates); "$CFO" map def hello >/dev/null
check "no change, no refresh" '[ "$(updates)" = "$n" ]'
echo 'def second(): pass' >> a.py
check "an edit of a file not in git yet refreshes it" '"$CFO" map def second | grep -q "def second"'
git add -A; git commit -qm a; "$CFO" map def second >/dev/null; echo 'def third(): pass' >> a.py; mkdir -p sub
check "an edit refreshes it, from a subfolder too" '(cd sub && "$CFO" map def third) | grep -q "def third"'
git checkout -q a.py
check "code that went away leaves the map; the exit code is Graphify's" '"$CFO" map def third >/dev/null; [ $? = 4 ]'
echo 'def fourth(): pass' >> a.py; n=$(updates); for i in 1 2 3; do "$CFO" map def fourth > "$T/o$i" & done; wait
check "lookups side by side refresh it once, and all answer" '[ "$(updates)" = $((n + 1)) ] && [ "$(cat "$T/o1" "$T/o2" "$T/o3" | grep -c fourth)" = 3 ]'
check "a long answer is cut, and kept whole in a file" 'out=$("$CFO" map query x); [ ${#out} -lt 8300 ] && f=$(printf "%s\n" "$out" | sed -n "s/^(cut.* see \(.*\))$/\1/p") && [ "$(wc -l < "$f" | tr -d " ")" = 2000 ]'
check "only lookups are let through" '! "$CFO" map update . >/dev/null 2>&1 && ! "$CFO" map >/dev/null 2>&1'


# ---- cfo merge: never blocked by the map, and commits a fresh one ----
git checkout -q -- a.py; git branch -f codefo/agent/t1; git checkout -q codefo/agent/t1; echo 'def merged(): pass' > b.py; git add b.py; git commit -qm b; git checkout -q main
echo 'def local(): pass' > c.py; "$CFO" map def local >/dev/null; rm c.py
check "the map changed here" 'git status --porcelain | grep -q "^ M graphify-out/graph.json"'
check "a merge goes on and stages the map of the merged code" '"$CFO" merge t1 >/dev/null && git show :graphify-out/graph.json | grep -q "def merged" && ! git show :graphify-out/graph.json | grep -q "def local"'
git commit -qm merge
check "after the commit everything is clean" '[ -z "$(git status --porcelain)" ]'
check "a real local change still stops a merge" 'echo x >> a.py; "$CFO" merge t1 2>&1 | grep -q "commit or stash"'; git checkout -q a.py
new hascode; echo 'def here(): pass' > a.py; "$CFO" init --yes >/dev/null 2>&1
check "init in a project with code commits its map" 'git show HEAD:graphify-out/graph.json | grep -q "def here" && [ -z "$(git status --porcelain)" ]'
cd "$T/fresh" || exit 1

# ---- again, off, existing projects, failures ----
n=$(wc -l < "$HOME/claude.log"); "$CFO" tools >/dev/null 2>&1
check "cfo tools again installs nothing" '[ "$(wc -l < "$HOME/claude.log")" = "$n" ] && [ "$(wc -l < "$HOME/pip.log" | tr -d " ")" = 1 ]'
echo '{ "enabledPlugins": { "ponytail@ponytail": false } }' > .claude/settings.local.json
check "who turned Ponytail off stays without it" '"$CFO" tools | grep -q "^ponytail: off" && grep -q false .claude/settings.local.json'
new none; "$CFO" init --yes --no-tools >/dev/null 2>&1
check "--no-tools leaves both out" 'grep -q "^TOOLS=..$" .codefo/config && [ ! -e .claude ] && [ ! -e graphify-out ] && ! "$CFO" map def x >/dev/null 2>&1'
new old; echo x > x; "$CFO" init --yes --no-tools >/dev/null 2>&1; grep -v '^TOOLS=' .codefo/config > c; mv c .codefo/config; git commit -qam old
"$CFO" server add here local >/dev/null 2>&1; "$CFO" sync >/dev/null 2>&1
check "in a project from before, cfo plan says what is missing" '"$CFO" plan 2>/dev/null | grep -q "^tools: ponytail.*cfo tools"'
check "cfo tools adds it, and plan is quiet again" '"$CFO" tools >/dev/null && grep -q true .claude/settings.local.json && ! "$CFO" plan 2>/dev/null | grep -q "^tools:"'
check "doctor shows both" '"$CFO" doctor 2>/dev/null | grep -q "^ponytail: on" && "$CFO" doctor 2>/dev/null | grep -q "^graphify: on"'
rm -rf "$CODEFO_CONFIG_DIR/tools"; touch "$HOME/no-network"
new offline; out=$("$CFO" init --yes 2>&1); rc=$?
check "without a network init goes on, and says how to try again" '[ $rc = 0 ] && git show HEAD:.codefo/config >/dev/null && [ "$(printf "%s\n" "$out" | grep -c "cfo tools")" -ge 2 ]'
check "a half installation is not left behind" '[ ! -e "$CODEFO_CONFIG_DIR/tools/graphify" ]'
rm "$HOME/no-network"; new asked; echo x > x; printf 'y\n\n\nn\n\n' | CFO_INTERACTIVE=yes "$CFO" init > "$T/asked.log" 2>&1
check "a person can say no" 'grep -q "Ponytail" "$T/asked.log" && grep -q "^TOOLS=..$" .codefo/config'

echo "cfo tools tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
