# The farm: using the server's CPUs

The GPU serves one agent at a time. The CPUs are mostly idle; for example, 32 cores at load 1 on the
reference server. `cfo farm` runs any command there, in a fresh checkout of MAIN (or of `--ref` — a local branch,
or `codefo/agent/<id>` to test an agent's branch). `JOBS` is exported as the core count, and `WORK` as a scratch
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
