# CodeFO: its DNA

What this project is, whatever else changes. Everybody reads it first and nobody changes it alone: a change needs the user's yes, and then `cfo dna accept`.

**What it does.** It makes a team of a strong AI (the captain) and free or cheap models (the crew), so that software is built with the best quality for the fewest tokens.

**Who it is for.** Developers and researchers, with a server, with several, or with only their own computer: programs, firmware, control panels, control, AI, biomedical signals, games.

**What it always respects, and never does.** The main branch is only for the captain, after a review. Agents never get credentials. No password, token or personal data in a file, a log or a commit. New repositories are private.
Nothing of the user is deleted without showing it first.

## Principles

- The captain saves tokens; the crew does the heavy work. A feature that costs the captain more than it saves does not go in.
- Saving never lowers the quality, of how it works nor of how it looks.
- It works for everybody: no server, GPU, provider or system is taken for granted.
- Every project it makes is organised, has real tests and can be understood without its history.
- The user can change any template, and decides what the project is.

## Decisions that hold

- One POSIX sh file, `bin/cfo`, for macOS and Linux: nothing to install or compile.
- Code, comments and documents of CodeFO in English; each project chooses its own language for documents.
- Skills made by others are fixed to a commit, with their licence, and chosen by type of project.
