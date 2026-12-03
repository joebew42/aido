---
max_turns: 60
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Bash, Write, Edit]
---

Plan the approved specification in `SPEC.md`, using `/aido:1-plan` if it is available. Run the
enabling refactoring analysis. Nobody is available to answer questions, so continue without an
architecture map. Defer every finding you confirm. Write the plan and its design notes into
`SPEC.md` and stop there: do not create a branch, commit anything, save anything outside this
repository or implement anything.
