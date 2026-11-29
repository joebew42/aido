# Let design notes say what matters first

> Working specification for this branch. Remove it before merging: revert the `docs: feature specification` commit.

## Context

The `## Design notes` that planning writes are hard for a person to read. Each answer is a long run
of file paths and symbols, such as twenty symbols under "Existing behaviour and abstractions to
reuse" or every test file under "Other modules or consumers affected", with method signatures and
packed sentences. The template in `/aido:1-plan` invites this: it asks for answers "whose answers
name files and symbols", in the shape `path` — `Symbol`, …, and no guideline says how an answer
should read. The previous change fixed the same problem for plan items.

## Intent

Each answer in `## Design notes` opens with one plain sentence saying what it means for the change,
then names only the files and symbols the build or a later check depends on. The seven answers stay,
so `/aido:2-implement` and `/aido:verify` can still check them against what was built.

## Out of scope

- the names and order of the seven answers
- plan items, already changed by the previous change
- the fields of a deferred finding listed in the notes

## Acceptance criteria

- AC1: When planning writes `## Design notes`, each answer opens with one plain sentence saying what
  it means for the change, before any file or symbol.
- AC2: When planning writes `## Design notes`, an answer names a file or symbol only when the build
  depends on it, and lists no tests to update, test helpers, method signatures or line numbers.
- AC3: When a deferred finding is listed in `## Design notes`, it still states every field of a
  finding.
- AC4: The guidelines show a `## Design notes` answer before and after, as they do for a plan item.

## Plan

1. **guidelines — design notes say what matters first** (AC1, AC2, AC3, AC4) — the rules for
   writing `## Design notes` move into `specification.md`, with the readability rules plan items
   already follow. inside-out: follows "Plan Items" in `specification.md` and "In a Plan" in
   `language.md`.
   - A new "Design Notes" part holds the seven answers. Each answer opens with one plain sentence,
     then names only the code the build depends on.
   - Tests to update, test helpers, method signatures and line numbers stay out.
   - A deferred finding listed there still states every field.
   - `/aido:1-plan` points to it from Step 6 and from the analysis brief, and drops "whose answers
     name files and symbols".
   - `language.md` gets an "In Design Notes" before/after pair, and `tests/skills.sh` checks the new
     rules.
2. **eval — plan writes readable design notes** (AC1, AC2) — a new eval case checks that the notes
   planning writes read this way. inside-out: follows `evals/plan-writes-readable-items`.
   - The analysis runs in this case. Nobody answers, so every finding gets no action.
   - The fixture tempts the notes to list many tests, helpers and symbols.
   - A grader passes `## Design notes` only if each answer opens with a plain sentence and lists no
     tests, helpers, signatures or line numbers.
   - `docs/evals.md` lists the case.
3. **release — bump the plugin's minor version** (AC1) — `plugin.json` goes to 6.7.0. inside-out:
   follows the bump in every earlier plugin change. The PR shows design notes before and after,
   since the format changes.

The enabling refactoring analysis was skipped.

## Refactorings

### r1. build the plan cases' TODO app in one fixture

- **Change:** Let `plan-writes-readable-items/fixture.sh` source the design-notes fixture, as
  `plan-rewords-contradictory-criteria/fixture.sh` sources its sibling, so the app and its spec live
  in one place.
- **Why:** Both fixtures build the same TODO app on `feat-complete-tasks`, with specs that differ by
  one sentence. A change to the app or the spec has to be made twice.
- **Where:**
  - `plugins/aido/evals/plan-writes-readable-design-notes/fixture.sh` — the whole script
  - `plugins/aido/evals/plan-writes-readable-items/fixture.sh` — the whole script
  - `tests/test_evals.py` — `ReadablePlanItems`, `ReadableDesignNotes`
- **Confidence:** medium — the copy is confirmed, but the smaller app may be deliberate, to keep the
  plan-items temptation apart.
- **Risk:** The plan-items case runs on a richer app, so its recorded results stop being comparable
  with earlier rounds until a billed run confirms it.

## Progress

- [x] 1. guidelines — design notes say what matters first
  - "Design Notes" in `specification.md` holds the seven answers and how each reads, with a TODO-app
    example
  - `language.md` has an "In Design Notes" pair
  - `/aido:1-plan` points to it from Step 6 and the analysis brief, and rewrites the subagent's notes
    when they don't read so
  - `tests/skills.sh` checks the new rules, and that no skill asks for notes as a list of files and
    symbols
- [x] 2. eval — plan writes readable design notes
  - case `plan-writes-readable-design-notes`: a TODO app with many small functions and three test
    helpers, where completing a task changes the stored line
  - the prompt runs the analysis, with no map and no action on any finding
  - one grader, `writes-readable-design-notes`, judges every answer in `## Design notes`
  - `tests/test_evals.py` checks the fixture starts green, holds the temptation, and has that grader
- [x] 3. release — bump the plugin's minor version
  - `plugin.json` goes from 6.6.0 to 6.7.0
- the final design review ran and recorded r1

- [x] r1. build the plan cases' TODO app in one fixture
  - `plan-writes-readable-items/fixture.sh` sources the design-notes fixture, so the plan-items case
    runs on the richer app, whose spec says tasks can be "added, listed, found and renamed"
  - `ReadablePlanItems` checks that both cases build the same app and spec, and drops the fixture
    checks `ReadableDesignNotes` already makes
  - the plan-items grader and `case.yaml` stay: the richer app keeps the same temptation
  - the plugin version stays at 6.7.0: only eval and test code changed

### Acceptance

- AC1: met — one run of `plan-writes-readable-design-notes` passed with aido and failed without it
- AC2: met — the same run's grader `writes-readable-design-notes` passed
- AC3: met — `tests/skills.sh` checks the rule in "Design Notes" in `specification.md`
- AC4: met — `tests/skills.sh` checks "In Design Notes" in `language.md`
