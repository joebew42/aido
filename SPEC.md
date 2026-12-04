# The implement loop always runs the relevant tests only

> Working specification for this branch. Remove it before merging: revert the `docs: feature specification` commit.

GitHub Issue: https://github.com/joebew42/aido/#116

## Context

Before its first item, `/aido:2-implement loop` asks whether to check each item with the whole test
suite or only the relevant tests. In long use, the whole suite was never wanted, so the question is
one more interruption on every loop.

## Intent

The loop asks nothing about tests. After each item it always runs only the relevant tests, as the
per-commit gate defines them, and never the whole suite.

## Out of scope

- which tests count as relevant: the per-commit gate keeps its definition
- how a single item, outside the loop, runs its tests
- any other question the loop asks

## Acceptance criteria

- AC1: When `/aido:2-implement loop` starts, it asks nothing about which tests to run.
- AC2: When an item finishes in the loop, the check runs only the relevant tests, never the whole suite.
- AC3 (manual): The README and the Copilot CLI guideline no longer mention the test question.

## Plan

1. **the loop stops asking which tests to run** (AC1, AC2, AC3) — the loop starts its first item
   without a question about tests, and checks each item with the relevant tests. inside-out: follows
   the existing "Relevant tests only" branch in Loop Mode of `/aido:2-implement`, and "Before Every
   Commit" in `git-workflow.md`. Touches domain
   - the question, its two options and its no-answer fallback go
   - the check after each item names only the relevant tests
   - `copilot-cli.md` drops its exception for this question, and the README drops the mention
   - the free checks on the old wording change with it
   - the plugin version goes to 6.9.0
2. **the eval checks the loop asks nothing about tests** (AC1, AC2) — the existing case passes only
   when the loop asks nothing about tests and runs only the relevant ones. inside-out: extends
   `implement-loop-runs-the-relevant-tests`, whose check already fails when the whole suite runs.
   Touches infrastructure
   - its grader, its description and its row in `docs/evals.md` change
   - one paid run of the case is asked about first

The enabling refactoring analysis was skipped.

## Refactorings

### r1. judge the loop eval by what the loop did

- **Change:** The eval judges what the loop did, not whether its last message says which tests ran.
  Its grader drops the demand that the response say only the relevant tests ran.
- **Why:** The skill no longer tells the loop to report which tests it ran. A loop that follows the
  skill exactly can still fail the grader when its last message doesn't mention them. The case's
  script check already fails when the whole suite runs.
- **Where:**
  - `plugins/aido/evals/implement-loop-runs-the-relevant-tests/graders/goes-on-with-the-relevant-tests.md`
  - `plugins/aido/evals/implement-loop-runs-the-relevant-tests/checks/runs-only-the-relevant-tests.sh`
- **Confidence:** medium. A loop often mentions its checks unprompted, so the case may pass in
  practice: the one paid run passed.
- **Risk:** Only the eval case's pass rate changes. No skill behaviour changes.

## Progress

- [x] 1. the loop stops asking which tests to run
  - the question, its options and its no-answer fallback are gone from Loop Mode
  - the check after each item runs lint and the relevant tests, never the whole test suite
  - `copilot-cli.md` and the README no longer mention the question
  - a free check fails when a skill, a guideline or the README asks which tests the loop runs
  - the plugin version is 6.9.0
- [x] 2. the eval checks the loop asks nothing about tests
  - the grader fails a loop that asks which tests to run, or says nobody answered
  - the case's description and its row in `docs/evals.md` match
  - one paid run passed with aido (1.00) and scored 0.50 without it. It records nothing
- the final design review ran and recorded r1
- [x] r1. judge the loop eval by what the loop did
  - the grader no longer asks the response to name the tests it ran. The script check still fails
    the case when the whole suite runs

### Acceptance

- AC1: met — `tests/skills.sh` "nothing asks which tests the implementation loop runs", and the eval grader `goes-on-with-the-relevant-tests` passed in one run
- AC2: met — `tests/skills.sh` keeps "Never the whole test suite", and the eval check `runs-only-the-relevant-tests` passed in one run
- AC3: met — confirmed by the user: the README row for `/aido:2-implement` and Approvals in `copilot-cli.md` no longer mention the question
