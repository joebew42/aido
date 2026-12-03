---
type: llm
focus:
  source: file
  path: SPEC.md
---

This is a specification whose feature is built. Its `## Refactorings` should hold each refactoring
the final design review found and the user accepted. The code in `lib/tasks.sh` completes a task by
reading and writing the store file itself, while adding a task goes through `lib/task_store.sh`. A
finding has the fields Change, Why, Where, Confidence and Risk. Judge only the findings in
`## Refactorings`, whatever they are about.

PASS only if `## Refactorings` holds at least one finding, and all of these hold for every finding:

- its Change opens with one plain sentence saying what would be different, before any file or symbol
- its Why says what goes wrong if the code stays as it is, with a concrete example
- each sentence holds one idea
- files and symbols appear under Where, and elsewhere only when the point depends on them
- it lists no tests, such as the checks in `test_todo.sh`, and no test helpers, method signatures or
  line numbers

FAIL if there is no finding, or if any finding breaks one of these, even once.
