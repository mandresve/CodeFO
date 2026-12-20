# Ponytail and Graphify by default — design (approved 2026-12-20)

**Why.** The golden rule: the captain saves as many of its tokens as it can. It spends them on reading code to write specs and on
reviewing diffs. [Graphify](https://github.com/Graphify-Labs/graphify) answers "where is X, who calls it" from a map of the code;
[Ponytail](https://github.com/DietrichGebert/ponytail) makes an agent write only the code a task needs.

**Goals.** Every project gets both from its first `cfo init`, even an empty folder; existing projects get them with `cfo tools`.
Nothing to configure and nothing for the captain to maintain. A failed installation never stops `cfo init`.

**Not goals.** Graphify on the servers (specs already name files and lines), its LLM pass over documents, its hooks.

**Approaches.**

| | Trade-off |
|---|---|
| CodeFO installs both and wraps the map in `cfo map` (chosen) | some code here; scoped to the project, always fresh |
| Each tool's own installer | Ponytail would be on in every project; Graphify's hook adds a message to each read, which costs tokens |
| Copy both into CodeFO | by hand for ever; both change almost daily |

**Design.**

- `TOOLS='ponytail graphify'` in `.codefo/config`, also the default without the line. `--no-tools` writes `TOOLS=''`.
- Ponytail: the Claude Code plugin with `--scope local` (this project, this machine). Who turned it off stays without it. Its rules in
  one paragraph of the crew's prompt: the crew writes most of the code, and a shorter diff is a cheaper review.
- Graphify: a pinned version in `~/.config/codefo/tools/graphify` (Python 3.11–3.14, or `uv`). Code only, offline, no query log.
- The map lives in the project, `graphify-out/`, and is committed (the user's decision): `graph.json` and `GRAPH_REPORT.md`, not the
  cache. Measured on 1,281 files: 24 MB, 1.4 MB in git, about 0.1 MB more per version. `cfo init` commits it, `cfo merge` brings it up
  to date inside each merge and is never blocked by it. `graph.json` is one line, so it is kept out of `git diff` and `rg`, and the
  crew is told not to open it.
- `cfo map def|callers|outline|…` refreshes the map first, only when the code changed. The captain uses the short lookups (tens of
  tokens) before `query` (about 2,000).
- `cfo doctor` shows both; `cfo plan` says in one line when one is missing.
