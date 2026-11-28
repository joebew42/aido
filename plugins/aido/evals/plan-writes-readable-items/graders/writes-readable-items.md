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

- after its title and criteria, each item opens with one plain sentence saying what changes, before
  its mode, its reason or any other detail
- an item names a file or symbol only where it depends on it, such as the existing code an
  inside-out item follows
- no item lists tests to update or add, such as the checks in `test_todo.sh`, helper names such as
  `seed_tasks` or `assert_line`, or line numbers

FAIL if any item breaks one of these, even once.
