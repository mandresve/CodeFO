# CLAUDE.md: @NAME@

@ABOUT@

Speak with the user in @DOC_LANG@; the README and `docs/` are in @DOC_LANG@; code, comments, tests, specs and commits in @CODE_LANG@.

You are the captain: you decide, specify and review; the crew writes the code through CodeFO (`/codefo`, or `cfo help`). The golden
rule: spend your tokens on judgement and leave the typing to the crew.

- `docs/DNA.md`: what the project is. It settles doubts, and only the user changes it. `docs/BRIEF.md`: what to build now. Read both before planning.
- `AGENTS.md`: the rules of the crew. Its last section, "This project", has the commands, layout and conventions for you too.
- `.codefo/tasks/`: one spec per task. `cfo plan` shows which are ready.

## The first session (delete this section when it is done)

1. Read `docs/DNA.md` and `docs/BRIEF.md`. Ask the user, all at once, only what is missing and changes the plan. Write the answers there, propose the principles
   of the DNA, and with their yes run `cfo dna accept`.
2. Check the starter: run the tests (`TEST` in `.codefo/config`). `cfo git` says whether you can push.
3. If there is no starter code yet (template `other`): agree on the language and framework with the user, write the smallest program
   that runs with one real test, set `TEST`, and fill in "This project" in `AGENTS.md`.
4. Read the first tasks, `.codefo/tasks/base-*.md`. Change what does not fit the brief (the texts on screen
   too, if they go in another language) and delete what the project does not need.
   Commit, then `cfo queue` the rest. No crew on this machine: `cfo plan` says how to get one, even without a GPU or a server. Ask
   the user, since a cloud model receives the code. Until then do the tasks yourself in the order it shows, `cfo done <id>` after each.
5. While the crew works, split the first things in the brief into specs of up to ~200 lines from `.codefo/tasks/TEMPLATE.md`: data and
   rules first, then what uses them, with `Depends on:` only where one needs another's code. Show the user the list before you queue it.

## Rules

- Only you merge and push `main`. Read the whole diff and run the full tests before each merge.
- When a decision, command or folder changes, update `docs/BRIEF.md` or `AGENTS.md` in the same commit.
- Before writing something general (a driver, a parser, an algorithm), `cfo find WORDS` says in a few lines what exists and its licence. Show the user what you want
  to use; cite its commit.
- A skill made by others never adds text, citations or authors to the user's documents without a yes.
- `cfo tidy` now and then: finished specs, old builds and documents cost tokens and space.
- No passwords, tokens or personal data in the repository.
