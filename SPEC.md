# Readable plan items

> Working specification for this branch. Remove it before merging: revert the `docs: feature specification` commit.

## Context

Plan items in `SPEC.md` are often hard to read. They start with why an item has its mode instead of
what it changes. They list every test to update, helper names and line numbers, and their sentences
hold several ideas. The guidelines allow this: "Plan Items" only says "Items use short sentences",
and its example items are one line each, with no body to copy.

## Intent

A person approving a plan understands each item on first read. Each item says what changes first,
in a few short lines, and names code only where the item depends on it. The implementer still finds
the details in the code.

## Out of scope

- the rules for modes, slices, layers and item order
- `## Design notes`, which keep naming files and symbols
- rewriting plans already committed

## Acceptance criteria

- AC1: When planning writes an item, it starts with one plain sentence saying what changes.
- AC2: When planning writes an item, it names a file or symbol only when the item depends on it,
  such as the code an inside-out item follows or the code a refactoring moves.
- AC3: When planning writes an item, it lists no tests to update, helper names or line numbers.
- AC4 (manual): The "Plan Items" example shows an item with a short body, and `language.md` has a
  before/after pair for a plan item.

## Plan

1. **guidelines — plan items say what changes first** (AC1, AC2, AC3, AC4) — inside-out: follows
   "Acceptance Criteria" in `specification.md`, which already sets the shape and length of a
   criterion.
   - "Plan Items" says each item opens with one plain sentence on what changes, then a few short
     lines.
   - It names code only where the item depends on it. Tests to update, helper names and line
     numbers stay out: the implementer finds them.
   - One item in its example gets a short body.
   - `language.md` gets an "In a Plan" before/after pair, and `tests/skills.sh` checks its heading.
2. **eval — plan writes readable items** (AC1, AC2, AC3) — inside-out: follows
   `evals/plan-names-each-items-mode`.
   - The fixture's change breaks several existing tests and helpers, which tempts a plan to list
     them.
   - A grader passes the plan only if every item opens with what changes, names code only where it
     depends on it, and lists no tests, helpers or line numbers.
   - `docs/evals.md` lists the case.
3. **release — bump the plugin's minor version** (AC1) — inside-out: follows the bump in every
   earlier plugin change. The PR shows a plan item before and after, since the format changes.

The enabling refactoring analysis was skipped.

## Refactorings

### r1. read grader frontmatter through one helper in the eval tests

- **Change:** Extract one helper next to `scaffold`, such as `grader_metas(case)`, that returns each
  grader's name with its frontmatter. Use it in the three tests that build this by hand.
- **Why:** Three test classes repeat the same loop over `graders/*.md`. A change to how graders are
  stored or parsed would have to be made in all three.
- **Where:**
  - `tests/test_evals.py` — `ReadablePlanItems.test_judges_the_plan_in_the_specification_once`
  - `tests/test_evals.py` — `ClashVerified.test_judges_the_report_for_both_criteria_verified_and_for_the_clash`
  - `tests/test_evals.py` — `ConventionBroken.test_judges_the_report_for_both_criteria_verified_and_for_each_broken_rule`
  - `tests/test_evals.py` — `scaffold`
- **Confidence:** medium — the loops are identical, but the repository may prefer each test to spell
  out its own setup.
- **Risk:** Low. Only test code changes, and `tests/all.sh` shows whether the three tests still pass.

## Progress

- [x] 1. guidelines — plan items say what changes first
  - "Plan Items" in `specification.md`: each item opens with what changes, before its mode; names
    code only where it depends on it; lists no tests, helpers or line numbers
  - the example's item 2 has a short body
  - `language.md` has an "In a Plan" pair; `tests/skills.sh` checks it and the new rules
- [x] 2. eval — plan writes readable items
  - case `plan-writes-readable-items`: completing a task adds a status to the stored line, which
    breaks three checks and the helpers `seed_tasks` and `assert_line`
  - one grader, `writes-readable-items`, judges every item in `## Plan`
  - `tests/test_evals.py` checks the fixture starts green, holds the temptation, and has that grader
- [x] 3. release — bump the plugin's minor version
  - `plugin.json` goes from 6.5.0 to 6.6.0
- the final design review ran and recorded r1
- [x] r1. read grader frontmatter through one helper in the eval tests
  - `grader_metas(case)` in `tests/test_evals.py` replaces the loop three tests repeated
  - the plugin version stays at 6.6.0: only test code changed

### Acceptance

- AC1: met — eval `plan-writes-readable-items`, grader `writes-readable-items`: 1/1 with aido, 0/1 without
- AC2: met — eval `plan-writes-readable-items`, grader `writes-readable-items`: 1/1 with aido, 0/1 without
- AC3: met — eval `plan-writes-readable-items`, grader `writes-readable-items`: 1/1 with aido, 0/1 without
- AC4: met — confirmed by the user: the "Plan Items" example's item 2 with a two-line body, and the "In a Plan" pair in `language.md`
