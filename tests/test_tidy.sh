#!/bin/sh
# cfo tidy and the project's DNA: what goes, and above all what never does. A throwaway HOME and a local "server"; no network.
#   sh tests/test_tidy.sh
set -u
CFO_HOME=$(cd "$(dirname "$0")/.." && pwd)
CFO="$CFO_HOME/bin/cfo"
T=$(cd "$(mktemp -d "${TMPDIR:-/tmp}/cfo-tidy.XXXXXX")" && pwd -P)
trap 'rm -rf "$T"' EXIT
unset LC_ALL LC_MESSAGES LANG; export CFO_NO_MODEL=1   # a real GPU and its model are not for the tests
export CFO_NO_DEPS=1   # nothing is installed by the tests
export HOME="$T/home" CODEFO_CONFIG_DIR="$T/home/.config/codefo" GIT_CONFIG_NOSYSTEM=1 CFO_INTERACTIVE=no CFO_TOOLS=''
export PATH=/usr/bin:/bin:/usr/sbin:/sbin CFO_SYSTEM_BIN=/nonexistent
mkdir -p "$HOME"; git config --global user.name tester; git config --global user.email tester@example.invalid
pass=0; fail=0
check() { if eval "$2"; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL: $1"; fi; }
old() { find "$1" -exec touch -t 202001010000 {} +; }
P="$HOME/codefo/projects/shop"
cat > "$HOME/agent.sh" <<'E2'
echo "$CFO_TASK" > "made-$CFO_TASK.txt"; git add -A; git commit -qm work; git push -q origin "agent/$CFO_TASK"; echo report > "$CFO_REPORT"
E2
"$CFO" server add here local >/dev/null; "$CFO" lane add w --local --cmd "sh $HOME/agent.sh" --slots 3 >/dev/null
mkdir "$T/shop"; cd "$T/shop" || exit 1
"$CFO" init --yes --template cli --lanes w --about "Sells bread" >/dev/null 2>&1

# ---- the DNA ----
check "a new project has its DNA, with the answers, accepted" 'grep -q "Sells bread" docs/DNA.md && [ -f .codefo/dna.sum ] && [ "$("$CFO" dna | head -1)" = "# shop: its DNA" ]'
check "the crew cannot touch it" '. ./.codefo/config; echo docs/DNA.md | grep -qE "$PROTECTED"'
echo more >> docs/DNA.md
check "a change that nobody accepted is said by plan and dna" '"$CFO" plan 2>/dev/null | grep -q "cfo dna accept" && "$CFO" dna | grep -q "git checkout docs/DNA.md"'
check "and stops being said once it is accepted" '"$CFO" dna accept >/dev/null && ! "$CFO" plan 2>/dev/null | grep -q "DNA:"'
git add -A; git commit -qm dna

# ---- what is finished, and what is not ----
for t in one two open; do printf '# Task `%s`: makes %s\n\nSize: small\nKind: code\n%0900d\n' $t $t 0 > .codefo/tasks/$t.md; done
printf '# Task `later`: needs one\n\nSize: small\nDepends on: one hand\n' > .codefo/tasks/later.md; printf '# Task `hand`: by the captain\n' > .codefo/tasks/hand.md
git add -A; git commit -qm specs
check "with nothing finished there is nothing to tidy" '"$CFO" tidy | grep -q "nothing to tidy"'
for t in one two open; do "$CFO" run $t >/dev/null; done; "$CFO" wait one two open --poll 1 >/dev/null
for t in one two open; do "$CFO" fetch $t >/dev/null; done
for t in one two; do "$CFO" merge $t >/dev/null; git commit -qm "merge $t"; done; "$CFO" rate one good >/dev/null
"$CFO" done hand >/dev/null; git commit -qm hand; "$CFO" sync >/dev/null
printf 'data/\n*.log\nsecret/\n' >> .gitignore; git add .gitignore; git commit -qm ignore
mkdir -p build/sub node_modules/x data secret dist/repo fresh/build target; echo o > build/sub/o; echo m > node_modules/x/m; echo d > data/d; echo s > secret/s; echo r > dist/r; echo n > fresh/build/n; echo k > .env; echo l > run.log; echo t > target/t
git init -q dist/repo; printf 'build/\ndist/\ntarget/\n' >> .gitignore; git add .gitignore; git commit -qm ignore2
old build; old data; old secret; old dist; old node_modules; old target; ln -s "$T/shop/data" coverage; echo coverage >> .gitignore; git commit -qam ignore3
echo "a note" >> .codefo/tasks/two.md
mkdir -p "$P/farm/2020-old" "$P/farm/new"; old "$P/farm/2020-old"
before=$(git rev-parse HEAD); listing=$(find . -path ./.git -prune -o -print | sort | cksum)
out=$("$CFO" tidy 2>&1)
check "without --yes it only says" '[ "$(git rev-parse HEAD)" = "$before" ] && [ "$(find . -path ./.git -prune -o -print | sort | cksum)" = "$listing" ] && [ -d "$P/tasks/one" ] && [ -d "$P/farm/2020-old" ] && printf "%s" "$out" | grep -q "cfo tidy --yes"'
check "it says what and how much" 'printf "%s" "$out" | grep -q "finished tasks: 2 specs" && printf "%s" "$out" | grep -q "would be removed: build target" && printf "%s" "$out" | grep -q "on here: 2 merged task(s) and 1 farm run(s) over 14 days old"'
dna=$(cksum < docs/DNA.md); out=$("$CFO" tidy --yes 2>&1)
check "a finished spec becomes a line, with its verdict and where its text is" 'grep -q "one.: makes one, good (" .codefo/tasks/DONE.md && [ ! -e .codefo/tasks/one.md ] && where=$(sed -n "s/.*makes one.*(\(.*\))$/\1/p" .codefo/tasks/DONE.md) && git show "$where" | grep -q "makes one"'
check "the ones done by hand too" 'grep -q "by the captain" .codefo/tasks/DONE.md && [ ! -e .codefo/tasks/done/hand.md ]'
check "a spec with changes that are not saved stays, and so do the change and the open ones" 'grep -q "a note" .codefo/tasks/two.md && [ -f .codefo/tasks/open.md ] && [ -f .codefo/tasks/later.md ] && git status --porcelain | grep -q "M .codefo/tasks/two.md"'
check "what depended on them can go on" '"$CFO" plan 2>/dev/null >"$T/o"; grep "^  later" "$T/o" | grep -q "ready" && ! grep -q "DONE" "$T/o"'
check "old builds go" '[ ! -e build ] && [ ! -e target ]'
check "what is recent, or not made by a build, or has a repository inside, or is a link, stays" '[ -f fresh/build/n ] && [ -f data/d ] && [ -f secret/s ] && [ -f .env ] && [ -f run.log ] && [ -d dist/repo/.git ] && [ -L coverage ]'
check "dependencies stay" '[ -f node_modules/x/m ]'
check "the server loses what is merged" '[ ! -e "$P/tasks/one" ] && ! git --git-dir="$P/origin.git" rev-parse -q --verify refs/heads/agent/one >/dev/null && [ ! -e "$P/farm/2020-old" ]'
check "and keeps what is not merged, reports and recent runs" '[ -f "$P/tasks/open/made-open.txt" ] && git --git-dir="$P/origin.git" rev-parse -q --verify refs/heads/agent/open >/dev/null && [ -f "$P/work/agent-report-one.md" ] && [ -d "$P/farm/new" ]'
check "the DNA is as it was" '[ "$(cksum < docs/DNA.md)" = "$dna" ]'
check "--deep takes dependencies and recent builds" '"$CFO" tidy --yes --deep >/dev/null 2>&1; [ ! -e node_modules ] && [ ! -e fresh/build ] && [ -f data/d ] && [ -f .env ]'
check "a second time there is nothing" 'git checkout -q .codefo/tasks/two.md; "$CFO" tidy --yes >/dev/null 2>&1; "$CFO" tidy | grep -q "nothing to tidy"'
git checkout -q -b other; check "it only works on main" '! "$CFO" tidy --yes >/dev/null 2>&1'; git checkout -q main

# ---- documents: found, never deleted ----
mkdir -p docs; echo "# Plan" > docs/old-plan.md; echo "# Used" > docs/used.md; echo "see docs/used.md" >> README.md; seq 500 > docs/long.md
git add -A; GIT_COMMITTER_DATE='2020-01-01T00:00:00' GIT_AUTHOR_DATE='2020-01-01T00:00:00' git commit -qm docs
out=$("$CFO" tidy --yes 2>&1)
check "old documents are a task for the crew, not a deletion" '[ -f docs/old-plan.md ] && grep -q "docs/old-plan.md. | 1 | 2020-01-01 | nothing links to it" .codefo/tasks/tidy-docs.md && grep -q "docs/long.md. | 500" .codefo/tasks/tidy-docs.md'
check "and the DNA, the README and what is in use are not in it" '! grep -qE "^\| .(docs/DNA|README|docs/used|docs/BRIEF)" .codefo/tasks/tidy-docs.md && ! grep -q "@FILES@" .codefo/tasks/tidy-docs.md'
echo "DNA='^docs/old-plan'" >> .codefo/config; rm .codefo/tasks/tidy-docs.md
check "DNA in the settings protects more" '"$CFO" tidy | grep "documents that" | grep -qv "old-plan"'
mkdir "$T/older"; cd "$T/older" || exit 1; echo 'test:' > Makefile; "$CFO" init --yes --lanes w >/dev/null 2>&1; sed -i.bak '/^PROTECTED/s/docs.*md|//' .codefo/config; rm .codefo/config.bak
check "an older project is told that it has no DNA" '"$CFO" plan 2>/dev/null | grep -q "DNA: this project has none"'
check "and a new text waits for a yes" '"$CFO" dna >/dev/null && "$CFO" plan 2>/dev/null | grep -q "waits for the user" && rm docs/DNA.md'
check "an older project gets its DNA when it asks" '"$CFO" dna | grep -q "fill it in" && "$CFO" dna accept >/dev/null && . ./.codefo/config && echo docs/DNA.md | grep -qE "$PROTECTED" && echo AGENTS.md | grep -qE "$PROTECTED"'

echo "cfo tidy tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
