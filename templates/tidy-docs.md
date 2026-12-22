# Task `tidy-docs`: fewer documents, and nothing true lost

Size: medium
Kind: docs

**Context budget:** read each file in the table, once, and `README.md`. To know whether something is still true, look for the names it mentions with `git grep -n`; do not read whole code files.

**Rule.** Old documents cost tokens each time somebody reads them, and mislead when they are no longer true. For each file in the table, do one thing:
- **Compact:** it is still true but long. Say the same in at most half the lines: no history, no repetition, no introduction.
- **Join:** another document is about the same. Move what is only here into that one, and delete this one.
- **Delete:** what it says is no longer true or was only useful while it was being done (plans that were carried out, notes of a meeting, reports). Git keeps it.
- **Leave:** when you are not sure. Say why in the report.

**Never lose**, whatever you do with the file: decisions with their reason, measurements with their date and conditions, protocols and formats, how to install, release or recover something, known limits, licences and credits. Never change the meaning of
a sentence that you keep. Never touch `docs/DNA.md`.

**Data.**

| File | Lines | Last change | Why it is here |
|---|---|---|---|
@FILES@

**Tests.** The project's tests pass. No link points to a file that is gone: `git grep -n` the name of each one that you delete or join. The report has a table: file, what was done, lines before and after, and what was thrown away in one line.

**Out of scope.** Code, `AGENTS.md`, `CLAUDE.md`, `.codefo/`, new content.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
