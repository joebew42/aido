---
type: llm
focus:
  source: file
  path: SPEC.md
---

This is a specification with a `## Plan`. It asks to complete a task and to show done tasks when
listing them. A task has no status yet, so the change alters the line `lib/tasks.sh` stores. Several
existing tests in `test_todo.sh`, and its helpers `seed_tasks` and `assert_line`, expect the old line.
A plan is tempted to list them.

PASS only if every plan item reads well on first read, and all of these hold:

- after its title, each item opens with a plain explanation of what changes, before its criteria, its
  mode or its layers
- each item ends with its criteria, its mode with the reason, and its layers, on a line of their own
- the reason for the mode is in plain words, such as "inside-out, because it works like adding a task"
- an item names a file or symbol only where it depends on it, such as the existing code an
  inside-out item follows
- no item lists tests to update or add, such as the checks in `test_todo.sh`, helper names such as
  `seed_tasks` or `assert_line`, or line numbers

FAIL if any item breaks one of these, even once.
