# Task `base-language`: the documents in @DOC_LANG@

Size: small
Kind: docs
Effort: low

**Context budget:** read `README.md` and each `docs/*.md`, once each. Nothing else.

**Rule.** What a person reads is in @DOC_LANG@. Code, comments, `AGENTS.md`, `CLAUDE.md` and everything under `.codefo/` stay in @CODE_LANG@.

**Data.** Translate `README.md` and every file under `docs/`: titles, text, tables and the comments between `<!--` and `-->`. What is already in @DOC_LANG@ stays word for
word. Never translate or change: commands, code blocks (only the comments after `#` in them), file names, links, HTML tags, names of programs, badge addresses, numbers, units, and the
exact messages and letters of a protocol. Natural, plain language, not word by word; a technical term without a usual translation stays in English.

**Tests.** The project's tests still pass. `git diff --stat` shows only `README.md` and `docs/`; every link and code block is still there (count them before and after).

**Out of scope.** New content, corrections of the content, file names.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
