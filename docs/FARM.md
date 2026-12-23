# The farm: using the server's CPUs

The GPU serves one agent at a time. The CPUs are mostly idle; for example, 32 cores at load 1 on the
reference server. `cfo farm` runs any command there, in a fresh checkout of MAIN (or of `--ref` — a local branch,
or `codefo/agent/<id>` to test an agent's branch). `JOBS` is exported as the number of cores it may use, and `WORK` as a scratch
folder. The project's `SETUP` runs first. When the run ends, or is cut, its checkout, `TMPDIR` and `cmake-*` builds are deleted; the logs and
what the command put in `$WORK` stay until `cfo tidy --yes` (14 days).

## The disk

If your build leaves something else in `$WORK`, name it in `.codefo/config`: `CLEAN='native build-*'` (paths inside `$WORK`, `*` allowed; an absolute
path or one with `..` is ignored). It goes when each run ends. CodeFO never cleans a run that a live process is using, and follows no symbolic link.
Runs made before 0.12 are only cleaned by you: `cfo tidy` shows them (`--list`: every one) and `cfo tidy --yes` removes what it showed.
It also says how much the runs keep and, when `CLEAN` is empty, which folders fill them.

`cfo plan` and `cfo doctor` warn when a server has less than 10 % of its disk free. Below 3 %, after one cleaning, no task or farm run starts there.

```sh
cfo farm -- 'make -j"$JOBS" test > "$WORK/t.log" 2>&1; tail -5 "$WORK/t.log"'
cfo farm --ref codefo/agent/add-x -- 'make -j"$JOBS" test'      # test an agent branch with all cores
cfo farm --sweep 500 -j 30 -- './build/sim --seed {i} --days 60'  # 500 runs, 30 at a time, {i} = 0..499
cfo farm-get 20261216-104500                                      # copy the logs here
```

A sweep prints `sweep: N runs, F failed, S s`, a line per server, and the first failures. Each run's output is
`run-<i>.log`, and its exit code is `run-<i>.code`.

With several servers ([SERVERS.md](SERVERS.md)), a sweep is split over the setup's `FARM_SERVERS` in proportion to
their CPUs (or `-j J` each), and every part runs at once. Run *i* is still `run-<i>.log`, on the server that ran
it; `cfo farm-get <id>` collects them all. A single command runs on the least loaded server, or `--on <alias>`.

## The build cache

Every farm run starts from an empty checkout, and so does every task: without a cache each one compiles everything again. `$CFO_BUILD_CACHE` is a folder
of the project on each machine that stays between runs and that the farm, the gates and the agents share.

- **ccache** uses it by itself on the machines that have it. CodeFO never installs it without asking: add `ccache 3.0` to `NEEDS`, then `cfo deps`.
- **Your own scripts** can keep anything there that is slow to make. Name each entry by the content it was made from (source, headers, flags, compiler
  version), and write it so that several jobs at once never see half of one:
  ```sh
  c="$CFO_BUILD_CACHE/$key.o"
  if [ -f "$c" ] && cp "$c" "$obj"; then touch "$c"; else
    cc $FLAGS -c "$src" -o "$obj" && cp "$obj" "$CFO_BUILD_CACHE/.$$.$key" && mv "$CFO_BUILD_CACHE/.$$.$key" "$c"; fi
  ```
- **Its limit** is `BUILD_CACHE_GB` in `.codefo/config` (5; 0 turns it off). Over it, the files that were touched longest ago go when a run ends.
  ccache gets half. A copy that fails halfway because its entry was just removed must count as "not there", as above.

## The cores

`JOBS` is the share of a job, and `nproc` says the same: build and test with one of them, not with a number of your own. A farm run, a gate or a sweep that is
alone has the whole machine. When another starts, they share the cores and the first one moves too; when one ends, the other gets them back. What the captain
starts counts double than an agent's gate, which also runs with `nice`. More than a quarter as many agents' gates as cores do not run at once: the next one waits (`CFO_MAX_JOBS`).
On Linux `taskset` enforces it. macOS has nothing like it: there `JOBS` and `nproc` only say it. `CFO_JOBS` sets `JOBS` by hand.

## What already passed

With `RESULT_CACHE='farm gate'` in `.codefo/config` (or only one of them; empty by default), a command that passed is not run again while nothing that could change it did:
the git tree, the command, the environment variables, the system and the versions of the compilers and tools. You get its log and `cached: this same tree
passed this command on …`. **Failures are never kept**, a tree with changes that are not committed always runs, and so does a sweep. `cfo farm --fresh` and `cfo gate --fresh`
run it anyway. What the command left in `$WORK` is not made again, only its log. In the gate this covers `TEST`; the branch and the protected paths are
checked every time, so keep such checks out of `TEST`. A project from before 0.12 needs `cfo gate --update` once. Leave it off where tests depend on the network, the
date or the machine's speed, and use `--fresh` for a benchmark.

## The summary

A farm run and the gate always end with the same lines (in the gate, `GATE: PASS` or `GATE: FAIL` still goes last):
```
summary: FAIL (exit 1), 1172 passed, 2 failed
  failed: a march that turns back keeps its load
  failed: save round trip
time: build 6 s, run 55 s, waited 0 s; 32 cores
log: farm/20261222-232313-26012/run.log on default
```
`--lines N` shows more of the output than the last 15 lines. CodeFO reads the numbers and names that doctest, Catch2, GoogleTest, CTest, pytest, unittest, Cargo, Vitest,
Jest, dotnet, `node --test` and Go print; what it cannot read it calls unknown. The project can say it itself, in the file `$CFO_SUMMARY`, and must for the build time
(the ready-made CMake gate does):
```sh
[ -z "${CFO_SUMMARY:-}" ] || printf 'build %s\npassed %s\nfailed %s\nFAIL %s\n' "$seconds" "$p" "$f" "$name" >> "$CFO_SUMMARY"
```
When the command sends the tests' output to a file, a line `read FILE` there makes CodeFO read that one.

## Good uses

1. **Parallel builds and tests.** Make the project's test build parallel and incremental first, so that each source
   compiles on its own. The first project, a C++17 game, went from 133 s to 53 s on 8 cores this way. The agent benefits too: it
   runs the tests many times per task.
2. **Property and determinism sweeps.** Run the same check over hundreds of seeds, for example:
   - replay equals live play;
   - a save round-trip changes nothing;
   - a catch-up after a long absence equals step-by-step play.
3. **Balance and simulation.** Bots with different profiles play whole runs headless. Collect the numbers from the
   logs and chart them.
4. **Fuzzing** parsers and loaders: a seed per run, and failures kept.
5. **Benchmarks** on a quiet machine, repeated N times.

## Not for the farm

- GUI and device tests, and anything that needs the user's machine or hardware.
- Builds for another CPU architecture that need emulation. They are possible with `--docker` in the setup, but slow.
- Anything that needs secrets.
