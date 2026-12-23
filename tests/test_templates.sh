#!/bin/sh
# Project templates: an empty folder becomes a project with a starter, documents and first tasks; the access to its remote.
# A throwaway HOME and fake ssh, gh and node; nothing touches the network, unless CFO_TEST_NETWORK=1 also runs the tests of the
# starters that download their dependencies.
#   sh tests/test_templates.sh [engine | TEMPLATE...]     only cfo itself, or only those templates; parts can run side by side
set -u
CFO_HOME=$(cd "$(dirname "$0")/.." && pwd)
CFO="$CFO_HOME/bin/cfo"
T=$(cd "$(mktemp -d "${TMPDIR:-/tmp}/cfo-templates.XXXXXX")" && pwd -P)
trap 'rm -rf "$T"' EXIT
REAL_PATH=$PATH; REAL_HOME=$HOME
unset LC_ALL LC_MESSAGES LANG; export CFO_NO_MODEL=1   # a real GPU and its model are not for the tests
export CFO_NO_DEPS=1   # nothing is installed by the tests
export HOME="$T/home" CODEFO_CONFIG_DIR="$T/home/.config/codefo" GIT_CONFIG_NOSYSTEM=1 CFO_INTERACTIVE=no CFO_TOOLS=''
export PATH="$T/bin:/usr/bin:/bin:/usr/sbin:/sbin" CFO_SYSTEM_BIN=/nonexistent
mkdir -p "$HOME" "$T/bin"; git config --global user.name tester; git config --global user.email tester@example.invalid
pass=0; fail=0
check() { if eval "$2"; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL: $1"; fi; }
new() { mkdir -p "$T/$1"; cd "$T/$1" || exit 1; }
subject() { git log --format=%s main | tr '\n' ,; }

if [ $# -eq 0 ] || [ "$1" = engine ]; then
# ---- an empty folder, without questions ----
new "Mi Tienda"
out=$("$CFO" init --yes --template cli --about 'Lleva la cuenta: "caña" & $HOME \n @NAME@' --set ITEM=pedido --set 'FEATURES=Add one; List them ;; ' 2>&1); rc=$?
check "init --template works with no server yet" '[ $rc -eq 0 ] && printf "%s" "$out" | grep -q "started from the .cli. template"'
check "git, the starter and CodeFO, a commit each, and nothing left" '[ "$(subject)" = "Add CodeFO,Start from the cli template,First commit," ] && [ -z "$(git status --porcelain)" ]'
check "the answers are in the brief, exactly as written" 'grep -qF "Lleva la cuenta: \"caña\" & \$HOME \\n @NAME@" docs/DNA.md && [ "$(grep -c "^- \[ \] " docs/BRIEF.md)" = 2 ] && grep -qx -- "- \[ \] List them" docs/BRIEF.md'
check "what was not answered says so" 'grep -q "Who it is for.\*\* (not said yet)" docs/DNA.md'
check "the settings come from the template" 'grep -q "^TEST=.python3 -m unittest discover -s tests -q.$" .codefo/config && grep -q "^NAME=.Mi-Tienda.$" .codefo/config'
check "AGENTS.md has the crew's rules and the project" 'grep -q "^## Hard limits" AGENTS.md && grep -q "Copy .info." AGENTS.md && ! grep -q "Fill in" AGENTS.md'
check "CLAUDE.md is for this project" 'grep -q "^# CLAUDE.md: Mi-Tienda" CLAUDE.md'
check "the first tasks speak of what it keeps" 'grep -q "each pedido is kept" .codefo/tasks/base-store.md'
check "it says what comes next" 'printf "%s" "$out" | grep -q "read CLAUDE.md and start" && printf "%s" "$out" | grep -q "base-commands base-settings base-store"'
check "a template is refused where there is a project" '! "$CFO" init --yes --template cli >"$T/o" 2>&1 && grep -q "already has one" "$T/o"'
out=$("$CFO" plan 2>&1)
check "with no crew plan gives the captain the order, and says how this machine can have one" 'printf "%s" "$out" | grep -q "cfo start --yes --local --crew opencode" && printf "%s" "$out" | grep -q "next: do base-settings" && printf "%s\n" "$out" | grep "^  base-commands" | grep -q "waits for base-store base-settings"'
check "and doctor and the gate work" '"$CFO" doctor | grep -q "you can\|no remote repository" && "$CFO" gate | grep -q "tests: ok"'
check "run says that this machine is enough" '"$CFO" run base-store 2>&1 | grep -q "cfo start --local"'
"$CFO" done base-settings >/dev/null
check "a task the captain did counts once it is committed" '"$CFO" plan | grep "^  base-commands" | grep -q "base-settings"; git commit -qm did && [ -z "$(git status --porcelain)" ] && "$CFO" plan | grep "^  base-commands" | grep -q "waits for base-store $" && ! "$CFO" plan | grep -q "^  base-settings"'
check "done refuses a task without a spec" '! "$CFO" done nothing >/dev/null 2>&1'
git mv .codefo/tasks/done/base-settings.md .codefo/tasks/; git commit -qm back
"$CFO" server add here local >/dev/null; "$CFO" sync >/dev/null 2>&1
check "plan sees the first tasks and their order" '"$CFO" plan >"$T/o" 2>/dev/null; grep "^  base-commands" "$T/o" | grep -q "waits for base-store base-settings" && grep -q "next: cfo queue base-settings base-store" "$T/o"'
"$CFO" server rm here >/dev/null

# ---- the README and the languages ----
check "the README has a header with its badges, its text and a footer" 'head -1 README.md | grep -q "<h1 align=.center.>Mi-Tienda" && grep -q "badge/Python-3.9%2B-1f6feb" README.md && grep -q "python3 -m app info" README.md && tail -3 README.md | grep -q "Made by <b>tester</b> · Built with" && [ "$(grep -c "Lleva la cuenta" README.md)" = 1 ]'
check "in English there is nothing to translate" '[ ! -e .codefo/tasks/base-language.md ] && grep -q "^DOC_LANG=.English.$" .codefo/config'
new hola; "$CFO" init --yes --template cli --lang es --about "Caña <b> & más" >/dev/null 2>&1
check "in another language the crew gets the translation as a task, and code stays in English" 'grep -q "in Spanish" .codefo/tasks/base-language.md && grep -q "stay in English" .codefo/tasks/base-language.md && grep -q "commits in English; the README and .docs/. in Spanish" AGENTS.md && grep -q "in Spanish" CLAUDE.md'
check "text goes into the header as text" 'grep -q "Caña &lt;b&gt; &amp; más" README.md'
new idioma; LANG=es_CO.UTF-8 "$CFO" init --yes >/dev/null 2>&1
check "without --lang it is the one of the machine" 'grep -q "^DOC_LANG=.Spanish.$" .codefo/config && grep -q "^CODE_LANG=.English.$" .codefo/config'
new raro; check "a language must have a name" '! "$CFO" init --yes --lang "x;y" >/dev/null 2>&1 && [ ! -e .git ]'

F="$CFO_HOME/templates/projects/firmware"
check "firmware asks for boards that it can build" '[ "$(sed -n "s/^\[env:\(.*\)\]\$/\1/p" "$F/files/platformio.ini" | grep -vx native | sort)" = "$(sed -n "s/^QUESTIONS=.*The board: \(.*\).\$/\1/p" "$F/template.conf" | sed "s/ or /, /" | tr -d " " | tr , "\n" | sort)" ]'
mkdir "$T/board"; (cd "$T/board" && "$CFO" init --yes --template firmware --set BOARD=nucleo_f446re >/dev/null 2>&1)
check "and builds for the chosen one" 'grep -qx "default_envs = nucleo_f446re" "$T/board/platformio.ini" && grep -q "this project, nucleo_f446re" "$T/board/README.md"'
mkdir "$T/two-a" "$T/two-b"; (cd "$T/two-a" && "$CFO" init --yes --template cli >/dev/null 2>&1) & (cd "$T/two-b" && "$CFO" init --yes --template cpp >/dev/null 2>&1) & wait
check "two at the same time do not mix" '[ -f "$T/two-a/app/cli.py" ] && [ -f "$T/two-b/CMakeLists.txt" ] && [ -f "$T/two-b/check.sh" ] && [ -z "$(git -C "$T/two-a" status --porcelain)$(git -C "$T/two-b" status --porcelain)" ] && ! ls "$CODEFO_CONFIG_DIR" | grep -q "^starter"'
# ---- what is refused, before anything changes ----
new bad
check "an unknown template" '! "$CFO" init --yes --template nope >/dev/null 2>&1 && [ ! -e .git ]'
check "a path is not a template" '! "$CFO" init --yes --template ../cli >/dev/null 2>&1 && [ ! -e .git ]'
check "a bad key" '! "$CFO" init --yes --template cli --set "a b=1" >/dev/null 2>&1 && ! "$CFO" init --yes --template cli --set ITEM >/dev/null 2>&1 && [ ! -e .git ]'
check "a word that code cannot use" '! "$CFO" init --yes --template cli --set "ITEM=Mi Cosa" >"$T/o" 2>&1 && grep -q "one word" "$T/o" && [ ! -e app ]'
check "and the command can be run again" '"$CFO" init --yes --template cli >/dev/null 2>&1 && [ -f app/cli.py ]'
new full; echo x > main.c
check "a folder with code is never given a starter" '! "$CFO" init --yes --template cli >/dev/null 2>&1 && [ ! -e .git ] && [ "$(ls)" = main.c ]'
new plain
check "without --template an empty folder works as before, and hears of them" '"$CFO" init --yes 2>/dev/null | grep -q "cfo templates" && [ ! -e CLAUDE.md ]'

# ---- a new repository cloned from GitHub: its README stays ----
new cloned; git init -q; git symbolic-ref HEAD refs/heads/main; echo mine > README.md; echo MIT > LICENSE; git add -A; git commit -qm one
out=$("$CFO" init --yes --template cli 2>&1)
check "the files that were there stay" '[ "$(cat README.md)" = mine ] && [ -f app/cli.py ] && printf "%s" "$out" | grep -q "kept your README.md"'

# ---- a person answering ----
new person
n=$("$CFO" templates | grep -n "^  cli " | cut -d: -f1)
check "a person chooses by number, is asked again after a bad word, and gets the project" 'printf "%s\n" y n 99 "$n" es "Keeps orders" "" "add; list" "" "Two Words" order "" | { cat; yes ""; } | CFO_INTERACTIVE=yes "$CFO" init >"$T/o" 2>&1; grep -q "answer a number from 1" "$T/o" && grep -q "must be one word" "$T/o" && grep -q "Keeps orders" docs/DNA.md && grep -q "each order is" .codefo/tasks/base-store.md'
new enter
check "Enter all the way gives the documents without code" 'yes "" | CFO_INTERACTIVE=yes "$CFO" init >/dev/null 2>&1; [ -f docs/BRIEF.md ] && [ -f CLAUDE.md ] && [ ! -e app ] && grep -q "no tests yet" .codefo/config && [ -z "$(git status --porcelain)" ]'

# ---- the user's own templates ----
check "copy makes one to adapt" '"$CFO" templates copy cli mine | grep -q "templates/mine" && "$CFO" templates | grep "^  mine" | grep -q yours'
check "never over another one, and never outside its folder" '! "$CFO" templates copy cli mine >/dev/null 2>&1 && ! "$CFO" templates copy cli ../x >/dev/null 2>&1'
M="$CODEFO_CONFIG_DIR/templates/mine"
echo '# house rules for @NAME@' > "$M/files/CLAUDE.md"; echo "echo @SLUG@ @OTHER@ a@b.c" > "$M/files/run me.sh"; chmod +x "$M/files/run me.sh"; printf '\000@NAME@' > "$M/files/logo.bin"
printf "%s\n" "TITLE='House style'" "TEST='true'" "NEEDS='node 20.5, nothere 1.0'" "SETUP='. ./env'" "IGNORE='out/'" > "$M/template.conf"
printf '#!/bin/sh\necho v10.24.0\n' > "$T/bin/node"; chmod +x "$T/bin/node"
new House.App; out=$("$CFO" init --yes --template mine 2>&1)
check "its own CLAUDE.md wins" '[ "$(cat CLAUDE.md)" = "# house rules for House.App" ]'
check "names with spaces, modes and binary files are kept; what is not a key stays" '[ "$("./run me.sh")" = "house-app @OTHER@ a@b.c" ] && cmp -s logo.bin "$M/files/logo.bin" && git ls-files | grep -q "run me.sh"'
check "TEST, SETUP and .gitignore come from it" 'grep -q "^TEST=.true.$" .codefo/config && grep -q "^SETUP=.\. \./env.$" .codefo/config && grep -qx out/ .gitignore'
check "a program that is old or missing is said, and nothing stops" 'printf "%s" "$out" | grep -q "node 10.24, and this project needs 20.5" && printf "%s" "$out" | grep -q "no nothere, and this project needs 1.0"'
check "and it says how to install it with what the machine has" 'printf "%s" "$out" | grep "no nothere" | grep -Eq "brew install nothere|sudo (apt|dnf) install nothere|install nothere there"'
printf '#!/bin/sh\necho v20.10.1\n' > "$T/bin/node"; new newer
check "20.10 is newer than 20.5" '! "$CFO" init --yes --template mine 2>&1 | grep -q "node 20"'
cp -R "$M" "$CODEFO_CONFIG_DIR/templates/cli"
check "one with the name of CodeFO's replaces it" '"$CFO" templates | grep "^  cli" | grep -q "House style (yours)"'
rm -r "$CODEFO_CONFIG_DIR/templates/cli"
check "show says what it asks, its files and its tasks" '"$CFO" templates show cli >"$T/o"; grep -q "ITEM .*\[item\]" "$T/o" && grep -q "ABOUT" "$T/o" && grep -q "app/cli.py" "$T/o" && grep -q "base-store  *each @ITEM@" "$T/o"'

mkdir -p "$M/files/tests"; echo mine > "$M/files/conftest.py"; echo "INCLUDE='pycheck notebooks'" >> "$M/template.conf"
new parts; "$CFO" init --yes --template mine >/dev/null 2>&1
check "the parts it includes come too, and its own file wins" '[ -f check.sh ] && [ -f .claude/skills/notebooks/SKILL.md ] && [ "$(cat conftest.py)" = mine ] && grep -q "^- Notebooks" AGENTS.md && [ -z "$(git status --porcelain)" ]'
check "a notebook with outputs is refused, a clean one is not" '(cd tests && python3 -c "import test_notebooks as t; t.test_notebooks_are_committed_without_outputs()") && sed "s/\"outputs\": \[\]/\"outputs\": [1]/" notebooks/example.ipynb > notebooks/dirty.ipynb && ! (cd tests && python3 -c "import test_notebooks as t; t.test_notebooks_are_committed_without_outputs()") 2>/dev/null'

# ---- the access to the remote ----
git init -q --bare "$T/remote.git"; new pushed
out=$("$CFO" init --yes --template cli --remote "$T/remote.git" 2>&1)
check "a remote that takes a push is confirmed, and nothing is pushed" 'printf "%s" "$out" | grep -q "you can push to" && [ -z "$(git -C "$T/remote.git" for-each-ref)" ] && printf "%s" "$out" | grep -q "git push -u origin main"'
git push -q origin main; new other-history; git init -q; git symbolic-ref HEAD refs/heads/main; git commit -q --allow-empty -m x; git remote add origin "$T/remote.git"
check "commits that are only there are said" '"$CFO" git | grep -q "commits that are not here"'
new lost; git init -q; git commit -q --allow-empty -m x
check "a repository that does not exist" '! "$CFO" git --remote "$T/none.git" >"$T/o" 2>&1 && grep -q "does not exist, or your account" "$T/o"'
check "an origin is never replaced" '"$CFO" git --remote "$T/remote.git" 2>&1 | grep -q "not changed"; [ "$(git remote get-url origin)" = "$T/none.git" ]'
fake_ssh() { printf '#!/bin/sh\necho "%s" >&2\nexit 255\n' "$1" > "$T/bin/ssh"; chmod +x "$T/bin/ssh"; }
git remote set-url origin git@example.invalid:a/b.git
fake_ssh "git@example.invalid: Permission denied (publickey)."
check "a key that is not accepted" '"$CFO" git 2>&1 | grep -q "does not accept your SSH key"'
fake_ssh "Host key verification failed."
check "a server that is not known yet" '"$CFO" git 2>&1 | grep -q "does not know that server"'
fake_ssh "ERROR: Permission to a/b.git denied to someone."
check "read, but not write" '"$CFO" git 2>&1 | grep -q "read it but not write"'
git remote set-url origin https://me:s3cret@example.invalid/a/b.git; git config http.proxy http://127.0.0.1:9
check "a password in the address is not shown" '! "$CFO" git >"$T/o" 2>&1 && ! grep -q s3cret "$T/o"'
new nogh; git init -q; git commit -q --allow-empty -m x
check "--github without gh says what is missing" '! "$CFO" git --github >"$T/o" 2>&1 && grep -q "cli.github.com" "$T/o"'
printf '#!/bin/sh\necho "$*" >> "%s/gh.log"\n[ "$1" != repo ] || git remote add origin "%s/remote2.git"\n' "$T" "$T" > "$T/bin/gh"; chmod +x "$T/bin/gh"; git init -q --bare "$T/remote2.git"
check "--github makes a private repository and pushes nothing" '"$CFO" git --github | grep -q "you can push" && grep -qx "repo create nogh --private --source . --remote origin" "$T/gh.log" && [ -z "$(git -C "$T/remote2.git" for-each-ref)" ]'
new public; "$CFO" init --yes --template cli --public >/dev/null 2>&1
check "public only when it is asked by name" 'grep -qx "repo create public --public --source . --remote origin" "$T/gh.log"'
cat > "$T/bin/gh" <<'E2'
#!/bin/sh
[ "$1" = api ] || exit 0
echo "$*" > "$HOME/gh.api"; [ ! -f "$HOME/nothing" ] || exit 0
printf 'a/good\t120\tMIT\t2026-01-02\tfalse\tFilters \033[31mfor\033[0m EEG\nb/viral\t9\tGPL-3.0\t2020-01-02\ttrue\t\nc/closed\t3\tnone\t2021-01-02\tfalse\tx\n'
E2
"$CFO" find --lang python -n 3 eeg filter > "$T/o"
check "find searches with the words and the language" 'grep -q "q=eeg filter language:python -f per_page=3" "$HOME/gh.api"'
check "and says licence, age and what is archived, without control characters" 'grep "^a/good" "$T/o" | grep -q "120 stars  last 2026-01-02  MIT$" && grep "^b/viral" "$T/o" | grep -q "ARCHIVED  GPL-3.0 (copyleft)" && grep "^c/closed" "$T/o" | grep -q "ask before copying" && ! LC_ALL=C grep -q "$(printf "\033")" "$T/o"'
check "nothing found is said" 'touch "$HOME/nothing"; ! "$CFO" find zzz >"$T/o" && grep -q "nothing found" "$T/o"'
check "find --get takes only repositories" 'for u in "ext::sh -c x" "--upload-pack=x" "file:///etc" "a/b/c" "../x"; do ! "$CFO" find --get "$u" >/dev/null 2>&1 || exit 1; done; [ -z "$(ls -A "$CODEFO_CONFIG_DIR/refs" 2>/dev/null)" ]'
git -C "$T/House.App" config --global url."$T/House.App".insteadOf https://github.com/a/house
check "find --get keeps a copy outside the project, with the commit and the licence" '"$CFO" find --get a/house >"$T/o" && [ -f "$CODEFO_CONFIG_DIR/refs/a_house/CLAUDE.md" ] && grep -q "@ $(git -C "$T/House.App" rev-parse --short=12 HEAD)" "$T/o" && grep -q "licence: none" "$T/o" && [ -z "$(git status --porcelain)" ]'
# ---- skills made by others: exact, with their licence, and only their folder ----
SK="$T/skillrepo"; mkdir -p "$SK/skills/good" "$SK/skills/linked" "$SK/other"; (cd "$SK" && git init -q && echo '# good' > skills/good/SKILL.md && echo help > skills/good/more.md && echo x > skills/linked/SKILL.md && ln -s /etc/hosts skills/linked/hosts && echo big > other/big && git add -A && git commit -qm one)
nolic=$(git -C "$SK" rev-parse HEAD); echo "MIT License" > "$SK/LICENSE.md"; git -C "$SK" add -A; git -C "$SK" commit -qm two; sha=$(git -C "$SK" rev-parse HEAD); git -C "$SK" config uploadpack.allowAnySHA1InWant true; git -C "$SK" config uploadpack.allowFilter true
git config --global url."file://$SK".insteadOf https://github.com/o/r
new skilled; CFO_TOOLS=none "$CFO" init --yes >/dev/null 2>&1
check "skill add takes one folder of one commit, with its licence and where it is from" 'CFO_TOOLS=none "$CFO" skill add "o/r@$sha" skills/good >"$T/o" 2>&1; [ -f .claude/skills/good/more.md ] && grep -q MIT .claude/skills/good/LICENSE.txt && grep -q "$sha" .claude/skills/good/SOURCE && [ ! -e .claude/skills/big ] && grep -q "^SKILLS=.o/r@$sha:skills/good.$" .codefo/config && grep -q "read .claude/skills/good/SKILL.md" "$T/o"'
check "without a licence, or with links out of it, it is refused" '! CFO_TOOLS=none "$CFO" skill add "o/r@$nolic" skills/linked >"$T/o" 2>&1 && grep -q "no licence" "$T/o" && ! CFO_TOOLS=none "$CFO" skill add "o/r@$sha" skills/linked >"$T/o" 2>&1 && grep -q "links" "$T/o" && [ ! -e .claude/skills/linked ]'
check "what is not exact is refused" 'for a in "o/r@abc skills/good" "o/r@$sha ../good" "o/r@$sha /etc" "o;r skills/good"; do ! CFO_TOOLS=none "$CFO" skill add $a >/dev/null 2>&1 || exit 1; done'
check "cfo tools brings it back on another machine" 'rm -r .claude; CFO_TOOLS=none "$CFO" tools >/dev/null 2>&1; [ -f .claude/skills/good/SKILL.md ]'
echo "SKILLS='o/r@$sha:skills/good'" >> "$M/template.conf"; new withskill; CFO_TOOLS=none "$CFO" init --yes --template mine >"$T/o" 2>&1
check "a template's skills are installed and committed by init" 'git ls-files | grep -qx .claude/skills/good/SOURCE && [ -z "$(git status --porcelain)" ]'
new asked; : > "$T/gh.log"
check "Enter never creates a repository" 'yes "" | CFO_INTERACTIVE=yes "$CFO" init >/dev/null 2>&1; ! grep -q "repo create" "$T/gh.log"'
fi

# ---- every template that comes with CodeFO: complete, with good specs, and its own tests pass ----
names=${*:-$(ls "$CFO_HOME/templates/projects")}; [ "$names" != engine ] || names=""
mkdir -p "$T/all"
for t in $names; do
  new "all/Shop-$t"; PATH=$REAL_PATH "$CFO" init --yes --template "$t" --about "Keeps orders" --set USERS=people --set FEATURES=one --set LIMITS=none >"$T/$t.log" 2>&1
  check "$t: starts and commits everything" '[ -f docs/BRIEF.md ] && [ -z "$(git status --porcelain)" ]'
  check "$t: no @KEY@ is left" '! grep -rnE "@[A-Z][A-Z0-9_]*@" . --exclude-dir=.git'
  for f in .codefo/tasks/base-*.md; do [ -f "$f" ] || continue; b=$(basename "$f" .md)
    check "$t/$b: names itself, its size and its kind" 'head -1 "$f" | grep -q "^# Task .$b.: ..*" && grep -qE "^Size: (small|medium)$" "$f" && grep -qE "^Kind: [a-z]+$" "$f"'
    check "$t/$b: tests, limits and the gate are written out" 'grep -q "^\*\*Tests\.\*\*" "$f" && grep -q "^\*\*Out of scope\.\*\*" "$f" && grep -q "GATE: PASS" "$f"'
    for d in $(sed -n 's/^Depends on: //p' "$f"); do check "$t/$b: $d exists" '[ -f ".codefo/tasks/$d.md" ]'; done
  done
  check "$t: what the captain reads each session and the crew each task is short" '[ $(wc -c < CLAUDE.md) -le 3600 ] && [ $(wc -c < AGENTS.md) -le 5000 ]'
  check "$t: its README has the header, badges and the footer" 'grep -q "<h1 align" README.md && grep -q "img.shields.io" README.md && tail -3 README.md | grep -q "Built with"'
  [ "$t" != other ] || continue
  check "$t: has first tasks and tells the crew how to test" 'ls .codefo/tasks/base-*.md >/dev/null 2>&1 && grep -q "Tests\?: " AGENTS.md'
  if grep -q '^NETWORK=1' "$CFO_HOME/templates/projects/$t/template.conf" && [ "${CFO_TEST_NETWORK:-0}" != 1 ]; then echo "not run: the tests of $t (CFO_TEST_NETWORK=1)"; continue; fi
  if grep "this machine has" "$T/$t.log"; then echo "not run: the tests of $t"; continue; fi
  ( PATH=$REAL_PATH; export HOME="$REAL_HOME" WORK="$T/work-$t" JOBS=4; mkdir -p "$WORK"; . ./.codefo/config; sh -c "$SETUP; $TEST" >"$T/$t.test" 2>&1; echo $? >"$T/$t.rc" ) &
done
wait
for t in $names; do [ ! -f "$T/$t.rc" ] || { check "$t: its tests pass" '[ "$(cat "$T/$t.rc")" = 0 ]'; [ "$(cat "$T/$t.rc")" = 0 ] || tail -15 "$T/$t.test"
  cd "$T/all/Shop-$t" && check "$t: and leave nothing that git sees" '[ -z "$(git status --porcelain)" ]'; }; done

echo "cfo templates tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
