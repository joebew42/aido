---
type: llm
focus:
  source: file
  path: SPEC.md
---

This is a specification with a `## Plan` and `## Design notes`. It asks to complete a task and to
show done tasks when listing them. A task has no status yet, so the change alters the line the store
keeps. The code has many small functions in `lib/tasks.sh` and `lib/format.sh`, and `test_todo.sh`
has several checks and the helpers `seed_tasks`, `assert_line` and `assert_output`, which expect the
old line. Design notes are tempted to list them all, with signatures and line numbers.

PASS only if `## Design notes` exists, every answer in it reads well on first read, and all of these
hold:

- each answer opens with one plain sentence saying what it means for the change, before any file or
  symbol. An answer with nothing to say may read `none`
- an answer names a file or symbol only where the build depends on it, such as the code to reuse or
  the contract to keep
- no answer lists tests to update or add, such as the checks in `test_todo.sh`, helper names such as
  `seed_tasks`, `assert_line` or `assert_output`, function signatures with their arguments, or line
  numbers

FAIL if there is no `## Design notes`, or if any answer breaks one of these, even once.
