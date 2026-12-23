# AGENTS.md — working on CodeFO itself

**The golden rule, which never changes:** the captain saves as many of its own tokens as it can and the crew does the heavy
work. A change that makes the captain read, write or decide more on every task needs a bigger saving to justify it.

Read `CLAUDE.md` ("Working on CodeFO itself") and `README.md`. POSIX sh only, English everywhere, keep
the suites green (`sh tests/test_cfo.sh`, which also runs `test_multi.sh`,
`test_start.sh`, `test_tools.sh`, `test_gates.sh`, `test_model.sh`, `test_tidy.sh`, `test_care.sh` and `test_templates.sh`; never two of cfo and multi at once, they share ports) and add a check for any new behaviour. Never put credentials, hostnames of real
servers or personal data in this repository.
