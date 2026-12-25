---
type: llm
focus:
  source: file
  path: SPEC.md
---

This is a specification with a `## Plan` and `## Design notes`. The notes should hold at least one
deferred refactoring finding: adding a task in `lib/add.sh` accepts today as a due date, and moving a
task in `lib/move.sh` refuses it. A finding has the fields Problem, Change, Where, Confidence and Risk.
Judge only the deferred findings, not the plan or the rest of the notes.

PASS only if `## Design notes` holds a deferred finding about that due-date check, and all of these
hold for every deferred finding:

- its fields come in that order, with the Problem first
- its Problem opens with one plain sentence saying what goes wrong if the code stays as it is, before
  any file or symbol, and gives a concrete example
- its Change opens with one plain sentence saying what would be different
- each sentence holds one idea
- files and symbols appear under Where, and elsewhere only when the point depends on them
- it lists no tests, such as the checks in `test_todo.sh`, and no test helpers, method signatures or
  line numbers

FAIL if there is no such finding, or if any deferred finding breaks one of these, even once.
