#!/bin/sh
# The first contact with CodeFO: folders without git or in disorder, the guided setup, the OpenCode lane, sizes, plan.
# A throwaway HOME, a local "server" and a fake npm registry on disk; nothing touches the network.
#   sh tests/test_start.sh
set -u
CFO_HOME=$(cd "$(dirname "$0")/.." && pwd)
CFO="$CFO_HOME/bin/cfo"
T=$(cd "$(mktemp -d "${TMPDIR:-/tmp}/cfo-start.XXXXXX")" && pwd -P)
trap 'rm -rf "$T"' EXIT
unset LC_ALL LC_MESSAGES LANG; export CFO_NO_MODEL=1   # a real GPU and its model are not for the tests
export CFO_NO_DEPS=1   # nothing is installed by the tests
export HOME="$T/home" CODEFO_CONFIG_DIR="$T/home/.config/codefo" GIT_CONFIG_NOSYSTEM=1 CFO_INTERACTIVE=no
export CFO_TOOLS=''   # Ponytail and Graphify have their own tests: test_tools.sh
export PATH=/usr/bin:/bin:/usr/sbin:/sbin CFO_SYSTEM_BIN=/nonexistent   # not the agents of the machine that runs this
mkdir -p "$HOME" "$CODEFO_CONFIG_DIR"; echo LLM_PORT=9 > "$CODEFO_CONFIG_DIR/config"   # nobody answers there: a real model may be on 8080
pass=0; fail=0
check() { if eval "$2"; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL: $1"; fi; }
new() { mkdir -p "$T/$1"; cd "$T/$1" || exit 1; }

# ---- a folder without git ----
new "My Messy App"
mkdir -p tests node_modules/x inner; echo 'import unittest' > tests/test_a.py; echo dep > node_modules/x/i.js
echo "PASS=1" > .env; printf 'k = "%s%s"\n' AKIA ABCDEFGHIJKLMNOP > "old config.py"; echo code > app.py
dd if=/dev/zero of=dump.bin bs=1048576 count=51 2>/dev/null
(cd inner && git init -q && git -c user.name=a -c user.email=a@b.invalid commit -q --allow-empty -m x)
for c in status sync gate plan "use" "run x"; do
  check "without git, '$c' says how to set it up and changes nothing" '"$CFO" $c 2>&1 | grep -q "cfo init --yes" && [ ! -e .git ]'
done
check "a no leaves the folder as it was" '! printf "n\n" | CFO_INTERACTIVE=yes "$CFO" init >/dev/null 2>&1 && [ ! -e .git ] && [ ! -e .codefo ]'
check "an end of input cancels" '! CFO_INTERACTIVE=yes "$CFO" init </dev/null >/dev/null 2>&1 && [ ! -e .git ]'
out=$("$CFO" init --yes 2>&1); rc=$?
check "init --yes works with no server yet" '[ $rc -eq 0 ] && printf "%s" "$out" | grep -q "next: cfo start --local"'
check "it makes the first commit on main, then CodeFO's own" '[ "$(git log --format=%s main | tr "\n" ,)" = "Add CodeFO,First commit," ]'
tracked=$(git ls-files)
check "the code is in" 'printf "%s\n" "$tracked" | grep -qx app.py && printf "%s\n" "$tracked" | grep -qx .codefo/config'
check "secrets, dependencies, big files and inner repositories are out" '! printf "%s\n" "$tracked" | grep -Eq "^\.env|node_modules|dump.bin|old config|^inner"'
check "every file is still on disk" '[ -f .env ] && [ -f dump.bin ] && [ -f "old config.py" ] && [ -d inner/.git ]'
check "it says what it left out" 'printf "%s" "$out" | grep -q "left out: old config.py" && printf "%s" "$out" | grep -q "left out: dump.bin"'
check "nothing is left uncommitted" '[ -z "$(git status --porcelain)" ]'
check "the project name is safe" 'grep -q "^NAME=.My-Messy-App.$" .codefo/config'
check "the test command is found" 'grep -q "^TEST=.python3 -m unittest discover -s tests.$" .codefo/config'
check "without an identity CodeFO signs" '[ "$(git log -1 --format=%an)" = CodeFO ]'
git config --global user.name tester; git config --global user.email tester@example.invalid

check "the home folder is refused" 'cd "$HOME" && ! "$CFO" init --yes >/dev/null 2>&1 && [ ! -e .git ]'
check "a folder of projects is refused" 'mkdir -p "$HOME/Documents" && cd "$HOME/Documents" && ! "$CFO" init --yes >/dev/null 2>&1 && [ ! -e .git ]'

# ---- a repository in disorder: no commits yet; another main branch and work in progress ----
new unborn; git init -q; echo a > a; git add a; "$CFO" init --yes >/dev/null 2>&1
check "a repository without commits gets its first one" 'git rev-parse -q --verify HEAD >/dev/null && git ls-files | grep -qx a'
new wip; git init -q; git symbolic-ref HEAD refs/heads/trunk; echo 1 > f; echo 1 > g; git add -A; git commit -qm one
echo 2 > f; echo 2 > g; git add g; echo new > h
out=$("$CFO" init --yes 2>&1)
check "the main branch is found" 'grep -q "^MAIN=.trunk.$" .codefo/config'
check "only CodeFO's files are committed; work in progress stays" '[ "$(git status --porcelain | tr "\n" ,)" = " M f,M  g,?? h," ] && printf "%s" "$out" | grep -q "3 uncommitted"'
check "init again changes nothing" '"$CFO" init --yes >/dev/null 2>&1; [ "$(git rev-list --count HEAD)" = 2 ]'

# ---- the guided setup, with the OpenCode lane from a fake registry ----
case "$(uname -s)" in Darwin) os=darwin ;; *) os=linux ;; esac
case "$(uname -m)" in arm64|aarch64) cpu=arm64 ;; *) cpu=x64 ;; esac
mkdir -p "$T/pack/package/bin"
cat > "$T/pack/package/bin/opencode" <<'E2'
#!/bin/sh
[ "$1" = --version ] && { echo "opencode v2.9.9"; exit 0; }
[ -z "${FAKE_QUOTA:-}" ] || { echo "Error: Free usage limit reached"; exit 1; }
[ ! -f "$HOME/quota-$CFO_TASK" ] || [ "$1" = strong ] || { echo half > half.txt; git add -A; git commit -qm half; git push -q -u origin "agent/$CFO_TASK"; echo "Error: Free usage limit reached"; exit 1; }
echo "$*" > "ran-$CFO_TASK.txt"; git add -A; git commit -qm work; git push -q -u origin "agent/$CFO_TASK"
echo "# report" > "$CFO_REPORT"
E2
chmod +x "$T/pack/package/bin/opencode"; (cd "$T/pack" && tar czf "$T/p.tgz" package)
sha="sha512-$(openssl dgst -sha512 -binary "$T/p.tgz" | openssl base64 -A)"
for v in "" -baseline -musl -baseline-musl; do d="$T/reg/@opencode/cli-$os-$cpu$v"; mkdir -p "$d"
  printf '{"version":"2.9.9","dist":{"integrity":"%s","tarball":"file://%s"}}' "$sha" "$T/p.tgz" > "$d/latest"; done
export CFO_NPM_REGISTRY="file://$T/reg"
check "plain cfo points a new user to the guided setup" '"$CFO" | grep -q "First time here? cfo start"'
check "start needs a person or --yes" '! "$CFO" start >/dev/null 2>&1'
check "start --yes refuses a bad server" '! "$CFO" start --yes --server nohost >/dev/null 2>&1'
new shop; echo 'test:' > Makefile; printf '\t@true\n' >> Makefile
out=$("$CFO" start --yes --local --crew opencode 2>&1)
check "start registers this machine" '"$CFO" servers | grep -q "^here .* up "'
check "start links cfo" '[ "$(readlink "$HOME/.local/bin/cfo")" = "$CFO_HOME/bin/cfo" ]'
check "start installs OpenCode in CodeFO's folder" '[ -x "$HOME/codefo/opencode/bin/opencode" ]'
check "start adds the free lane as an api lane" 'grep -q "^KIND=api" "$CODEFO_CONFIG_DIR/lanes/deepseek.conf" && grep -q "flash-free" "$CODEFO_CONFIG_DIR/lanes/deepseek.conf"'
check "start sets up the folder it runs in, with git" 'grep -q "^LANES=.deepseek.$" .codefo/config && [ "$(git rev-list --count main)" = 2 ]'
check "the project is synced" '[ -d "$HOME/codefo/projects/shop/repo/.git" ]'
check "doctor lists the agent CLIs" '"$CFO" doctor | grep "agent CLIs" | grep -q opencode'
check "start again adds nothing" '"$CFO" start --yes --local --crew opencode >/dev/null 2>&1; [ "$(ls "$CODEFO_CONFIG_DIR/lanes" "$CODEFO_CONFIG_DIR/servers" | grep -c "conf$")" = 2 ]'
sed -i.bak 's/sha512-./sha512-_/' "$T/reg/@opencode/cli-$os-$cpu"*/latest
cp "$HOME/codefo/opencode/bin/opencode" "$T/before"
check "a download that does not match its hash is not installed" '! "$CFO" agent install opencode --on here >/dev/null 2>&1 && cmp -s "$T/before" "$HOME/codefo/opencode/bin/opencode" && [ -z "$(ls -d "$HOME/codefo/opencode/new."* 2>/dev/null)" ]'

# ---- sizes: the tightest lane first; plan ----
for t in s1 m1 l1; do cp .codefo/tasks/TEMPLATE.md .codefo/tasks/$t.md; done
sed -i.bak 's/^Size: .*/Size: small/' .codefo/tasks/s1.md; sed -i.bak 's/^Size: .*/**Size:** Large/' .codefo/tasks/l1.md; rm -f .codefo/tasks/*.bak
git add -A; git commit -qm tasks
check "a large task is refused when no lane takes it" '"$CFO" run l1 2>&1 | grep -q "is large and no lane"'
"$CFO" lane add strong --cmd "$HOME/codefo/opencode/bin/opencode strong" --api --takes large >/dev/null
sed -i.bak "s/^LANES=.*/LANES='strong deepseek'/" .codefo/config; rm -f .codefo/config.bak; git commit -qam lanes
check "a sentence that starts with Size: is not a size" '{ echo "Size: one feature or fix"; } > "$T/legacy.md" && cp "$T/legacy.md" .codefo/tasks/zy.md && "$CFO" plan | grep "^  zy " | grep -q "no size"; rm .codefo/tasks/zy.md'
check "a bad size is refused" 'echo "Size: huge" > .codefo/tasks/zz.md; ! "$CFO" run zz >/dev/null 2>&1; rm .codefo/tasks/zz.md'
check "lane add refuses a bad --takes" '! "$CFO" lane add q --takes huge >/dev/null 2>&1'
out=$("$CFO" plan)
check "plan shows the ready tasks and what to run" 'printf "%s\n" "$out" | grep -q "next: cfo queue l1 m1 s1"'
check "a small task goes to the lighter lane, though it is listed last" '"$CFO" run s1 | grep -q "lane deepseek"'
check "a large one goes to the strong lane" '"$CFO" run l1 | grep -q "lane strong"'
"$CFO" wait s1 l1 --poll 1 >/dev/null; "$CFO" fetch s1 >/dev/null
check "the opencode preset passes the model and the prompt" 'git show codefo/agent/s1:ran-s1.txt | grep -q -- "run --standalone --auto --title agent-s1 -m opencode/deepseek-v4.1-flash-free You are"'
out=$("$CFO" plan)
check "plan shows the lane's record and drops what ran" 'printf "%s\n" "$out" | grep "^  deepseek" | grep -q "1 of 1 tasks ended well" && printf "%s\n" "$out" | grep -q "next: cfo queue m1$"'

# ---- a provider out of quota: the task moves to another lane the project accepts ----
LIM="$CODEFO_CONFIG_DIR/limits"; LG="$CODEFO_CONFIG_DIR/ledger.tsv"
FAKE_QUOTA=1 "$CFO" run m1 --lane deepseek >/dev/null; out=$("$CFO" wait m1 --poll 1)
check "a task put on a lane with --lane stays there, and wait explains the limit" 'printf "%s" "$out" | grep -q "limit ran out" && ! printf "%s" "$out" | grep -q "agent started"'
check "the lane rests: lanes and plan say so" '"$CFO" lanes | grep "^deepseek" | grep -q "out of quota" && "$CFO" plan | grep "^  deepseek" | grep -q "0 free.*out of quota"'
check "a new small task goes past the resting lane" '"$CFO" run s1 | grep -q "lane strong"'
check "--lane still reaches it" '"$CFO" wait s1 --poll 1 >/dev/null; "$CFO" run s1 --lane deepseek | grep -q "lane deepseek"'
"$CFO" wait s1 --poll 1 >/dev/null
touch -t 202001010000 "$LIM/deepseek"
check "after the rest the lane takes tasks again" '! "$CFO" lanes | grep -q "out of quota"'
touch "$HOME/quota-m1"; "$CFO" run m1 >"$T/m1.out"; out=$("$CFO" wait m1 --poll 1)
check "without --lane wait moves the task and waits for it there" 'grep -q "lane deepseek" "$T/m1.out" && printf "%s" "$out" | grep -q "agent started: m1 .*lane strong" && printf "%s" "$out" | grep -q "task m1 (strong@here): finished, exit 0"'
"$CFO" fetch m1 >/dev/null
check "the second attempt starts from main and its branch is the one fetched" 'git cat-file -e codefo/agent/m1:ran-m1.txt 2>/dev/null || git cat-file -e codefo-here/agent/m1:ran-m1.txt; ! git cat-file -e codefo/agent/m1:half.txt 2>/dev/null'
check "the first attempt's commits are kept" 'git -C "$HOME/codefo/projects/shop/origin.git" cat-file -e attempt/m1:half.txt'
check "the ledger records the limit" 'grep -q "m1.limit.deepseek@here" "$LG"'
"$CFO" lane add deepseek --agent opencode --takes medium >/dev/null
check "adding the lane again ends its rest" '! "$CFO" lanes | grep -q "out of quota"'
"$CFO" lane add weak --cmd "$HOME/codefo/opencode/bin/opencode strong" --takes small >/dev/null
"$CFO" lane add away --cmd "$HOME/codefo/opencode/bin/opencode strong" --api --servers nowhere >/dev/null
sed -i.bak "s/^LANES=.*/LANES='weak deepseek away'/" .codefo/config; rm -f .codefo/config.bak; git commit -qam lanes
"$CFO" run m1 >/dev/null; "$CFO" wait m1 --poll 1 >"$T/m1.out" & wpid=$!
n=0; while kill -0 $wpid 2>/dev/null && [ $n -lt 30 ]; do sleep 1; n=$((n + 1)); done; kill $wpid 2>/dev/null
check "no lane for its size, or only on a server that is not there: wait ends, and never uses a lane outside LANES" 'grep -q "no other lane takes it" "$T/m1.out" && ! grep -q "agent started" "$T/m1.out"'
"$CFO" lane add deepseek --agent opencode --takes medium >/dev/null
"$CFO" lane add slow --cmd "sleep 4; $HOME/codefo/opencode/bin/opencode strong" --api --takes medium >/dev/null
sed -i.bak "s/^LANES=.*/LANES='deepseek slow'/" .codefo/config; rm -f .codefo/config.bak; git commit -qam lanes
"$CFO" run s1 --lane slow >/dev/null; "$CFO" run m1 >/dev/null; out=$("$CFO" wait m1 --poll 1)
check "with every other lane busy the task waits for a slot" 'printf "%s" "$out" | grep -q "task m1 (slow@here): finished, exit 0" && [ "$(printf "%s\n" "$out" | grep -c "is out of quota")" = 1 ]'

# ---- who is best for a task: size, the captain's reviews by kind, and what the task prefers ----
for l in ana bob; do "$CFO" lane add $l --cmd "$HOME/codefo/opencode/bin/opencode strong" --takes medium >/dev/null; done
"$CFO" lane add big --cmd "$HOME/codefo/opencode/bin/opencode strong" --takes large >/dev/null
sed -i.bak "s/^LANES=.*/LANES='big ana bob'/" .codefo/config; rm -f .codefo/config.bak
for t in k1 k2 k3 k4; do printf 'Size: small\nKind: tests\n' > .codefo/tasks/$t.md; done; printf 'Size: small\nKind: docs\n' > .codefo/tasks/kd.md
git add -A; git commit -qm crew
order() { "$CFO" crew "$1" | sed -n 's/^  \([a-z]*\) .*fit.*/\1/p' | tr '\n' ' '; }
check "without reviews: the tightest fit, then the project's order" '[ "$(order k1)" = "ana bob big " ]'
"$CFO" run k1 --lane bob >/dev/null; "$CFO" run k2 --lane ana >/dev/null; "$CFO" wait k1 k2 --poll 1 >/dev/null
check "fetch asks for the verdict" '"$CFO" fetch k1 | grep -q "cfo rate k1"'
check "rate refuses a bad verdict and a task that never ran" '! "$CFO" rate k1 great >/dev/null 2>&1 && ! "$CFO" rate k4 good >/dev/null 2>&1'
check "rate records the lane, the size, the kind and the note" '"$CFO" rate k1 good "all of it" >/dev/null && grep -q "rated.bob@here, good, small, tests, all of it" "$LG"'
check "a good review puts the lane first" '[ "$(order k3)" = "bob ana big " ] && "$CFO" crew k3 | grep -q "best: bob"'
check "cfo run follows the ranking" '"$CFO" run k3 | grep -q "lane bob"'
"$CFO" wait k3 --poll 1 >/dev/null
"$CFO" rate k1 bad >/dev/null
check "a second verdict on a task replaces the first" '"$CFO" crew k4 | grep "^  bob" | grep -q "tests: 0 good, 0 fixed, 1 bad"'
"$CFO" rate k3 bad >/dev/null
check "a lane that is bad at a kind twice comes last, even after a stronger lane" '[ "$(order k4)" = "ana big bob " ]'
check "but not for another kind" '[ "$(order kd)" = "ana bob big " ]'
echo "Prefer: bob, big" >> .codefo/tasks/k4.md
check "the captain's preference wins" '[ "$(order k4)" = "bob big ana " ]'
echo "Prefer: nobody" >> .codefo/tasks/kd.md
check "a preferred lane the project does not accept is never used, and is said" '"$CFO" crew kd 2>&1 | grep -q "does not accept" && [ "$(order kd 2>/dev/null)" = "ana bob big " ]'
check "a bad kind is refused" 'echo "Kind: magic" > .codefo/tasks/zz.md; ! "$CFO" run zz >/dev/null 2>&1; rm .codefo/tasks/zz.md'
check "crew without a task shows the reviews by kind" '"$CFO" crew | grep -q "tests  *fit .*2 bad"'
git checkout -q .codefo/tasks
# The local model is the first officer; free cloud models help with small tasks.
"$CFO" lane add home --local --cmd "$HOME/codefo/opencode/bin/opencode strong" >/dev/null
"$CFO" lane add free --agent opencode >/dev/null; "$CFO" lane add paid --agent codex >/dev/null
check "what a lane takes by default: local medium, free cloud small, paid large" '"$CFO" lanes | grep "^home" | grep -q "up to medium" && "$CFO" lanes | grep "^free" | grep -q "up to small" && "$CFO" lanes | grep "^paid" | grep -q "up to large"'
sed -i.bak "s/^LANES=.*/LANES='free paid home'/" .codefo/config; rm -f .codefo/config.bak
printf 'Size: medium\n' > .codefo/tasks/km.md; printf 'Kind: code\n' > .codefo/tasks/kn.md; printf 'Size: large\n' > .codefo/tasks/kl.md
check "a small task goes to the local model first, then to a free one" '[ "$(order k3)" = "home free paid " ]'
check "a medium task, or one without a size, never goes to the free one" '[ "$(order km)" = "home paid " ] && [ "$(order kn)" = "home paid " ]'
sed -i.bak "s/^LANES=.*/LANES='free home'/" .codefo/config; rm -f .codefo/config.bak
check "a task over ~200 lines is refused: split it" '"$CFO" run kl 2>&1 | grep -q "split it into tasks of up to ~200 lines"'
# Effort: Kilo with a local model gets it in its settings; codex and claude as a flag; another agent says it cannot.
printf '#!/bin/sh\necho "cfg=$KILO_CONFIG_CONTENT effort=$CFO_EFFORT" > "$CFO_REPORT"\n' > "$HOME/bin-kilo"; chmod +x "$HOME/bin-kilo"
"$CFO" lane add kil --local --model llama/q-1.5 --cmd "$HOME/bin-kilo" >/dev/null
sed -i.bak "s/^LANES=.*/LANES='kil free'/" .codefo/config; rm -f .codefo/config.bak
printf 'Size: small\nEffort: low\n' > .codefo/tasks/ef.md
check "the effort reaches a local model through Kilo's settings" '"$CFO" run ef | grep -q "effort low" && "$CFO" wait ef --poll 1 >/dev/null && grep -qF "cfg={\"provider\":{\"llama\":{\"models\":{\"q-1.5\":{\"options\":{\"reasoningEffort\":\"low\"}}}}}} effort=low" "$HOME/codefo/projects/shop/work/agent-report-ef.md"'
mkdir -p "$T/fakebin"; printf '#!/bin/sh\ncase "$*" in *apply-template*xhigh*) echo "{\\"prompt\\":1}" ;; *apply-template*) exit 22 ;; *) exec /usr/bin/curl "$@" ;; esac\n' > "$T/fakebin/curl"; chmod +x "$T/fakebin/curl"
eff() { sed -n 's/.*effort=//p' "$HOME/codefo/projects/shop/work/agent-report-ef.md"; }
printf 'Size: small\nEffort: high\n' > .codefo/tasks/ef.md
check "high is the highest level the model accepts" 'CFO_SYSTEM_BIN="$T/none" PATH="$T/fakebin:$PATH" "$CFO" run ef >/dev/null && "$CFO" wait ef --poll 1 >/dev/null && [ "$(eff)" = xhigh ]'
check "and high where the model server cannot tell" '"$CFO" run ef >/dev/null && "$CFO" wait ef --poll 1 >/dev/null && [ "$(eff)" = high ]'
check "without the line the model keeps its default" '"$CFO" run k3 --lane kil >/dev/null; "$CFO" wait k3 --poll 1 >/dev/null; grep -qx "cfg= effort=" "$HOME/codefo/projects/shop/work/agent-report-k3.md"'
check "a lane that cannot pass it on says so" '"$CFO" run ef --lane free 2>&1 | grep -q "does not pass the effort on"; "$CFO" wait ef --poll 1 >/dev/null'
"$CFO" lane agent kil opencode >/dev/null
cp "$HOME/codefo/opencode/bin/opencode" "$T/oc.keep"; printf '#!/bin/sh\necho "cfg=$OPENCODE_CONFIG_CONTENT args=$*" > "$CFO_REPORT"\n' > "$HOME/codefo/opencode/bin/opencode"
check "lane agent: OpenCode drives the local model, described by CodeFO with its effort" '"$CFO" run ef >/dev/null && "$CFO" wait ef --poll 1 >/dev/null && grep -qF "\"models\":{\"q-1.5\":{\"name\":\"q-1.5\",\"limit\":{\"context\":131072,\"output\":32768},\"options\":{\"reasoningEffort\":\"high\"}}}" "$HOME/codefo/projects/shop/work/agent-report-ef.md" && grep -q "args=run .*-m llama/q-1.5" "$HOME/codefo/projects/shop/work/agent-report-ef.md"'
check "its settings are valid JSON, with the effort and without" 'sed -n "s/^cfg=\(.*\) args=run .*/\1/p" "$HOME/codefo/projects/shop/work/agent-report-ef.md" | python3 -m json.tool >/dev/null && "$CFO" run k3 --lane kil >/dev/null && "$CFO" wait k3 --poll 1 >/dev/null && sed -n "s/^cfg=\(.*\) args=run .*/\1/p" "$HOME/codefo/projects/shop/work/agent-report-k3.md" | python3 -m json.tool >/dev/null'
cp "$T/oc.keep" "$HOME/codefo/opencode/bin/opencode"
check "lane agent goes back to Kilo, and is refused for a cloud lane" '"$CFO" lane agent kil kilo >/dev/null && grep -q "^LANE_CMD=.*kilo run" "$CODEFO_CONFIG_DIR/lanes/kil.conf" && ! "$CFO" lane agent free kilo >/dev/null 2>&1'
check "a local OpenCode lane needs its model named" '! "$CFO" lane add nomodel --agent opencode --local >/dev/null 2>&1'
check "codex and claude get it as a flag" '"$CFO" lane add cl --agent claude >/dev/null; grep -q "model_reasoning_effort=" "$CODEFO_CONFIG_DIR/lanes/paid.conf" && grep -q -- "--effort" "$CODEFO_CONFIG_DIR/lanes/cl.conf"'
check "a bad effort is refused" 'echo "Effort: huge" > .codefo/tasks/ef.md; ! "$CFO" run ef >/dev/null 2>&1'
rm -f .codefo/tasks/ef.md
git checkout -q .codefo; rm -f .codefo/tasks/km.md .codefo/tasks/kn.md .codefo/tasks/kl.md

# ---- a person answering; another project with the same name ----
mkdir -p "$T/other/shop"; cd "$T/other/shop" || exit 1; echo x > x
check "a person can accept the proposals with Enter" 'yes "" | CFO_INTERACTIVE=yes "$CFO" init >"$T/int.log" 2>&1 && [ "$(git rev-list --count main)" = 2 ]'
check "a person is asked before code goes to a provider; Enter means no" '! grep -q "^LANES=.*deepseek" .codefo/config'
check "a second project with the same name gets its own" 'grep -q "^NAME=.shop-[0-9a-f]*.$" .codefo/config && [ "$(ls "$HOME/codefo/projects" | grep -c "^shop")" = 2 ]'
check "the first one is untouched" '[ "$(git -C "$HOME/codefo/projects/shop/origin.git" rev-parse main)" = "$(git -C "$T/shop" rev-parse main~1)" ] || git -C "$T/shop" cat-file -e "$(git -C "$HOME/codefo/projects/shop/origin.git" rev-parse main)"'
new later; git init -q; echo x > x; git add -A; git commit -qm x
check "a project command offers the setup, then goes on" 'yes "" | CFO_INTERACTIVE=yes "$CFO" sync 2>/dev/null | grep -q "server: (here)"'

echo "cfo start tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
