# Let refactoring findings say what matters first

> Working specification for this branch. Remove it before merging: revert the `docs: feature specification` commit.

## Context

Refactoring findings are hard to read. They start with files and symbols, pack several ideas into one
sentence, and don't say clearly what goes wrong if the code stays as it is. The question about a
finding is the opposite: one line, too little to decide on. #113 and #114 fixed similar problems for
plan items and design notes.

## Intent

A person understands a finding on first read. The question about it says what would change and what
goes wrong without it, so they can decide. Every finding follows the same wording rules, whichever
check found it, both when it is shown and when it is saved.

## Out of scope

- how findings are searched for, confirmed, classified or recommended
- the fields a finding has, and their names
- rewriting findings that are already saved
- showing the risk and confidence in the question: they stay in the saved finding, shown when the user asks

## Acceptance criteria

How a finding reads:

- AC1: When a finding is written, its Change opens with one plain sentence saying what would be different, before any file or symbol.
- AC2: When a finding is written, its Why says what goes wrong if the code stays as it is, with an example the code supports.
- AC3: When a finding is written, it keeps to one idea per sentence and lists no tests, test helpers, method signatures or line numbers.
- AC4: When a finding is written, files and symbols appear under Where, and elsewhere only when the point depends on them.

How a finding is shown:

- AC5: When the user is asked about one finding, the question shows two short lines: what would change, then what goes wrong without it.
- AC10: When findings are shown in a list, each takes one line saying what would change and why.

Where the rules apply:

- AC7: When any check writes or saves a finding, it follows the same rules: before planning, while coding, in the final design review and in `/aido:assess-architecture`.

The examples and checks:

- AC8 (manual): The guidelines show a full example finding, and a before and after pair that is easy to follow.
- AC9: One eval case checks how a finding from the check before planning reads, and one checks the final design review.

## Plan

1. **refactor: ask for a deferred refactoring's files once** (enabling) — a deferred refactoring names
   its files only under Where. The second request for them, in "What Progress Records" of
   `/aido:2-implement`, is removed. Touches application
2. **say how a finding is written** (AC1, AC2, AC3, AC4, AC7, AC8) — every finding starts with what
   would be different, then says what goes wrong without it. inside-out: follows "Design Notes" in
   `specification.md`. Touches domain
   - the rules sit with the finding's fields in `systemic-refactoring.md`, where every check already
     looks
   - that file gets a full example finding, and `language.md` gets a before and after pair
   - a session rewords a subagent's finding that breaks the rules
   - the free checks on the old wording change with it
   - the plugin version goes to 6.8.0
3. **show a finding in two lines, or one in a list** (AC5, AC7, AC10) — a question gives what would
   change and what goes wrong on separate lines, and a list keeps one line. inside-out: follows
   **Showing a finding** in `systemic-refactoring.md`. Touches domain
4. **check a finding from planning with an eval** (AC9) — a new case judges how a deferred finding
   reads in `SPEC.md`. outside-in: it is unknown whether the analysis finds the same problem on every
   run. Touches infrastructure
   - slice 1: the case's code makes the analysis find a problem, and the finding reaches `SPEC.md`
   - slice 2: the case judges the finding's wording
   - each paid run is asked about first
5. **check a final design review finding with an eval** (AC9) — the case that already records a
   refactoring also judges how it reads. inside-out: follows the grader in
   `plan-writes-readable-design-notes`, and extends `implement-review-records-refactorings`. Touches
   infrastructure

## Design notes

- **Where it belongs:** the wording rules sit with a finding's fields, because every check already
  points there. `plugins/aido/guidelines/systemic-refactoring.md` — **What every finding states**
- **Existing behaviour and abstractions to reuse:** one rule already decides how a finding is shown,
  so both the question and the list form go there. `plugins/aido/guidelines/systemic-refactoring.md` —
  **Showing a finding**, **Asking about a finding**
- **Boundaries that must hold:** the field names, their order and the classes stay as they are. Skills
  point to the rules and don't repeat them. Saved findings are left alone.
- **Other modules or consumers affected:** the free checks fix some of the old wording word for word,
  so they change with it. `tests/skills.sh`. The list of eval cases gains the new case.
  `docs/evals.md`
- **Enabling refactorings (planned):** item 1, which asks for a deferred refactoring's files once
- **Deferred:** none
- **Open questions:** none

## Refactorings

### r1. say how a finding is shown outside a question

- **Change:** The rule for showing a finding says which form applies outside a question. The plan
  approval then has one clear answer.
- **Why:** The rule names a question about one finding, and a list. The plan approval is neither when
  one finding is deferred. An agent can pick either form, so the same approval can read differently
  each time.
- **Where:**
  - `plugins/aido/guidelines/systemic-refactoring.md` — **Showing a finding**
  - `plugins/aido/skills/1-plan/SKILL.md` — "Approve the plan"
- **Confidence:** medium. An agent may already read the notes as a list, and no eval covers this
  approval.
- **Risk:** The free checks hold both forms word for word, so a reworded form must change there too.

## Progress

- [x] 1. refactor: ask for a deferred refactoring's files once
  - "What Progress Records" in `/aido:2-implement` no longer asks for the files a second time
- [x] 2. say how a finding is written
  - the wording rules and a full example finding are in `systemic-refactoring.md`
  - the before and after pair is in `language.md`
  - the plugin version is 6.8.0
- [x] 3. show a finding in two lines, or one in a list
  - both forms are in **Showing a finding** in `systemic-refactoring.md`
  - added on request, outside the plan: the plugin and marketplace descriptions say spec-first and agentic
- [x] 4. check a finding from planning with an eval
  - Item 4 slices built: the finding reaches `SPEC.md`; the case judges the finding's wording
  - the example findings in the guidelines use task titles, so the case's due-date finding can't copy them
  - two paid runs, one per slice, passed with aido and failed without it. They ran without a sandbox,
    which can't start on this machine, with the user's approval. Nothing was recorded
- [x] 5. check a final design review finding with an eval
  - the case that records a refactoring also judges how it reads
  - one paid run passed with aido. It ran without a sandbox, with the user's approval. Nothing was recorded
- [x] r1. say how a finding is shown outside a question
  - outside a question, a finding always takes the one-line form, even when there is only one

The final design review ran and recorded r1.

### Acceptance

- AC1: met — `tests/skills.sh` checks the Change wording rule
- AC2: met — `tests/skills.sh` checks the Why wording rule
- AC3: met — `tests/skills.sh` checks the rules on one idea per sentence and on what is left out
- AC4: met — `tests/skills.sh` checks the rule on files and symbols
- AC5: met — `tests/skills.sh` checks the two-line form and that a question uses it
- AC10: met — `tests/skills.sh` checks the one-line form
- AC7: met — `tests/skills.sh` checks that the rules cover every check that writes or saves a finding
- AC8: met — confirmed by the user: the full example in `systemic-refactoring.md`, and the before and
  after pair in `language.md`
- AC9: met — `ReadableFinding` and `ReviewRecordsRefactorings` in `tests/test_evals.py`, and one paid
  run of each case
