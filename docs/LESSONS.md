# Lessons and measurements

Add a dated line for each finding that changes how tasks are written or how the server is set up.

## First project: a C++17 game (2026-12-15/16)

Setup: RTX 4090, llama.cpp, Qwen3.8-27B `UD-Q4_K_XL`, about 50 tokens/s, Kilo CLI. The project is a C++17 game
with a pure simulation library and doctest tests.

| Date | Task | Result |
|---|---|---|
| 12-15 | `storage-warn` | Failed. With a 64k context the model explored freely, made about 50 reads and ran out of context before writing code. **Fixes:** a 128k context, one slot (`-np 1`), and a q8_0 KV cache (~21.5 of 24 GB); tasks now name exact files and line ranges. |
| 12-16 | `hero-levels`, run 1 | Failed. The model wrote all the code inside its reasoning and hit the 16k output limit. **Fixes:** a 32k output limit, and a prompt line: "never write code in your reasoning; write it with the edit tools". |
| 12-16 | `hero-levels`, run 2 | Passed the gate. Review: small fixes. The model also fixed a link flag the server needed (`-pthread`). |
| 12-16 | `hero-tomes` | Passed on the first run in about 35 minutes; about 130 lines of code plus 150 of tests. Review: one line of indentation and a merge conflict in a log file. |

| 12-16 | eight tasks in a row | All passed the gate on the first run: 77–331 lines, 7–43 min, 18 min on average (`cfo ledger`). Specs of 38–92 lines with a read budget ("start writing after at most 10 reads"). |
| 12-16 | speculative decoding | `--spec-type draft-mtp,ngram-mod`: 49.6 → 135–153 tokens/s (`cfo server bench`); answers identical but for near ties (braces or not). The next task, 77 lines, took 7 minutes. |
| 12-16 | Gemini free tier | 20 requests a day per model; a task needs 50–100. An API lane needs a paid key. |
| 12-16 | Codex as crew | Its `workspace-write` sandbox keeps `.git` read-only even in an added folder: the agent fixed and gated but could not commit. **Fix:** `COMMIT=cfo`, CodeFO commits and pushes when it ends. |
| 12-18 | OpenCode + free DeepSeek V4.1 Flash | Five small Python tasks on a toy project, all through the gate on the first run: 42–282 lines, 27–54 s, 9–16 requests each. Hidden tests found one spec miss (a lone `\r` in a CSV name) and one unsafe half-done state the spec did not forbid: review all-or-nothing code. No daily limit met in 71 requests. |
| 12-18 | Effort of the local model | Qwen3.8 had always run at its highest effort (`xhigh`), the default of its chat template. It knows `low`, `medium` and `xhigh` (`high` means `xhigh`). Kilo drops `--variant` without a word when the model's settings do not list it: CodeFO sets the option itself. Measured below. |
| 12-18 | Kilo 7.9.0 or OpenCode 2.6.4 for the local model | Qwen3.8-27B, three tasks, `low` and `high` effort, one run each (12). All passed the gate. Before the task Kilo sends ~64k characters of instructions and 22 tools, OpenCode ~27k and 12. Totals at `high`: Kilo 255 s, 62k prompt tokens processed, 1 of 3 tasks clean in the hidden tests; OpenCode 274 s, 29k, 2 of 3. At `low`: Kilo 270 s, 56k, 1 of 3; OpenCode 217 s, 28k, 1 of 3. OpenCode was never worse on a task and leaves more context free; one run each is a hint, not proof. `low` saved ~20% with OpenCode and nothing with Kilo. No run made `fulfil` all-or-nothing: the spec has to ask for it. |
| 12-18 | Three more free models of OpenCode | Three of those tasks, one run each, all through the gate. Muse Ember 1.1: every hidden test, 13–45 s. Hy4 Flash: 30–115 s, DeepSeek's same two misses (lone `\r`, half-done `fulfil`). SubQ Savant 1.4: 37–107 s, those two and a non-ASCII digit accepted as a price. Two of the three left the same unsafe half-done state: a spec must ask for all-or-nothing in words. |

**Time vs. tokens.** For a 300-line task the model needs about 35 minutes. The coordinator adds about 15 minutes for the
spec and 10–15 for the review and integration. Writing the same code directly would take the coordinator an
estimated 10–20 minutes plus its test cycle. Delegation is slower in wall time but far cheaper in coordinator
tokens. It wins when the coordinator does other work in parallel.

**CPUs.** The project's native tests compiled in one compiler call, on one core. Compiling each file to its own
object in parallel, and recompiling only what changed (using the `.d` dependency files), took the build from 133 s
to 53 s cold and about 30 s warm on an 8-core Mac. The 32-core server gains more. Since the agent runs the
tests many times per task, a faster test loop shortens every task.

**What the model does well:**
- data plus simulation rules plus tests, when they copy an existing pattern;
- UI rows that copy a neighbour;
- localisation, when the texts are given.

**What it does poorly:**
- open-ended exploration;
- choosing values;
- anything needing taste.

## 2026-12-20: a map of the code for the captain

Measured on a copy of Dominion (1,281 files; bytes printed, about 4 per token):

| To learn | Reading | `cfo map` |
|---|---|---|
| what is in `city_ui.cpp` | 268,320 (the file) | 2,062 (`outline`) |
| what is in `store.cpp` | 48,189 | 2,327 |
| where one function is and who calls it (5 functions) | 2,429 (`git grep -nw`) | 1,193 (`def` + `callers`) |

- The saving is in `outline`: it replaces opening a file. For one symbol `grep -n` costs about the same.
- The map has holes: two symbols for `defdb.cpp` (104 KB), none for a header its parser could not read. No answer is not a "no".
- `query` printed 30 KB on a small project, so `cfo map` cuts every answer at 8 KB.
- Refreshing takes 1–2 s on a small project and about 10 s on Dominion, only when the code changed. Without `third_party` the map goes
  from 24 to 8 MB.
- Ponytail: its authors report 26% less cost; JetBrains measured about 10% in July 2026 with an earlier version. Not measured here yet.
