# Make what aido writes easier to read

> Working specification for this branch. Remove it before merging: revert the `docs: feature specification` commit.

## Context

The specifications, plans and refactoring suggestions aido writes are hard to read. The sentences are
short, but they pack in too much, use abstract words and mix in aido's own terms. The writing rules
already ask for plain words, but they have no example of a plan item, a refactoring or a progress note.

## Intent

A person understands a specification, a plan item, a suggested refactoring or a progress note the first
time they read it. They don't need to know aido's terms. The skills can still find everything they need
in the file.

## Out of scope

- changing how planning, implementing or the design review work
- rewriting specifications and refactoring ideas that are already saved
- rewriting the text of the skills and guidelines themselves in the new style

## Acceptance criteria

How aido writes:

- AC1: The writing rules say that simple beats short: two easy sentences are better than one dense one.
- AC2: The writing rules ask for sentences that say who does what, and for everyday names instead of
  abstract ones.
- AC3: The writing rules show a before and after example of a plan item, a refactoring and a progress
  note, all from a TODO app.

Plan items:

- AC4: A plan item explains the change first. Its criteria, mode and layers come last, on their own line.
- AC5: A plan item still gives the reason for its mode, in plain words.

Suggested refactorings:

- AC6: A refactoring starts with the problem, then says what would change. This is the same in the
  specification, in saved ideas and in the questions aido asks.
- AC7: When a saved refactoring uses the old format, the skills can still read it.

Progress notes:

- AC8: A progress note keeps only what matters later: surprises, decisions and gaps. It doesn't list
  what went as planned. The ticked items and the result of each criterion stay.

The result:

- AC9 (manual): A plan item, a refactoring and a progress note written with the new rules are easy to
  understand on first read.

## Plan

1. **Explain the change first in a plan item**
   - The title and a plain explanation come first. The criteria, mode and layers move to the last line.
   - That line still says why the mode was chosen, such as "inside-out, because it works like adding a
     task".
   - The eval checks for plan items expect the new order.

   *AC4, AC5 · inside-out, because it rewrites the rules already in "Plan Items" in
   `specification-structure.md` · guidelines, evals*

2. **Start a refactoring with the problem**
   - A refactoring now reads: Problem, Change, Where, Confidence, Risk. "Problem" replaces "Why".
   - Questions about a refactoring use the same order: the problem, then the change.
   - Planning can still read saved ideas that say "Why".
   - The eval checks for refactorings expect the new order.

   *AC6, AC7 · inside-out, because it rewrites the rules already in `systemic-refactoring.md` ·
   guidelines, skills, evals*

3. **Keep progress notes short**
   - A note is written only for a surprise, a decision or a gap.
   - Everything the next session or another skill needs stays: ticked items, mode changes, slices, work
     left, deferred refactorings and the result of each criterion.

   *AC8 · inside-out, because it trims the list already in "What Progress Records" in `/aido:2-implement`
   · guidelines, skills*

4. **Add the new writing rules and examples**
   - The rules say: simple beats short, say who does what, and use everyday names.
   - Three new examples show a plan item, a refactoring and a progress note, before and after. They use
     the formats from steps 1 to 3.

   *AC1, AC2, AC3 · inside-out, because it adds to the rules and examples already in `language.md` ·
   guidelines*

5. **Try the new style and release it**
   - Write one sample of each with the new rules, and show them to the user.
   - Ask the user before running the matching evals, because they cost money.
   - Raise the plugin version to 6.12.0.

   *AC9 · inside-out, because it follows the release steps in `AGENTS.md` · plugin manifest*

The enabling refactoring analysis was skipped.

## Refactorings

## r1. Describe the note format next to the other Progress formats

- **Problem:** An agent can write a mode change as a `Surprise:` note, and `/aido:3-organize-commits`
  would miss it. The note format is only in `/aido:2-implement`, while the other Progress formats are
  in the specification structure. Nothing says that a mode change keeps its own line. A `Gap:` note
  overlaps with a `deferred` or `unchecked` criterion in the same way.
- **Change:** The specification structure also describes the note format: the three labels, one line
  each. It says that mode changes, slices and criterion results keep their own lines, and are never
  written as notes. `/aido:2-implement` still says when to write a note, and points there for the
  format.
- **Where:**
  - `plugins/aido/skills/2-implement/SKILL.md` — "What Progress Records"
  - `plugins/aido/guidelines/specification-structure.md` — "Acceptance in Progress", "Items in
    Progress", "Modes and Slices in Progress"
- **Confidence:** medium. The overlap is in the files, but no run has shown an agent making this
  mistake.
- **Risk:** The free checks hold the current wording, so they change with it. The progress examples
  must still match the format.

## r2. Ask for simple sentences everywhere

- **Problem:** Two older lines still ask for short sentences, although the writing rules now say that
  simple beats short. An agent that follows them can still write short, dense sentences.
- **Change:** Both lines ask for simple sentences instead. Nothing else in the guidelines is reworded.
- **Where:**
  - `plugins/aido/guidelines/language.md` — "Use Plain Words, Not Workflow Terms", last line
  - `plugins/aido/guidelines/systemic-refactoring.md` — "What every finding states", first line
- **Confidence:** medium. Both lines are in the files, but nobody has measured whether they change what
  an agent writes.
- **Risk:** Low. No free check holds either line.

## Progress

- [x] 1. Explain the change first in a plan item
  - [x] the rules and examples in "Plan Items" in `specification-structure.md`
  - [x] the `plan-writes-readable-items` eval check expects the new order
  - [x] `tests/skills.sh` checks the rules and the shape of every example item
  - Decision: `(enabling)` moves to the last line, in the place of the criteria.
  - Decision: an outside-in item lists its slices in the explanation. The last line names only the
    unknown.
  - Decision: the phases of a main plan have no last line. They keep their criteria after the title.
  - Decision: the practice projects in the evals keep plans in the old format, because changing them
    means paying to record their results again.
- [x] 2. Start a refactoring with the problem
  - [x] the rules, example and templates in `systemic-refactoring.md` and `specification-structure.md`
  - [x] questions and lists show the problem, then the change
  - [x] `/aido:1-plan` reads saved ideas in the new format and both older ones
  - [x] the `plan-writes-a-readable-finding` and `implement-review-records-refactorings` eval checks
    expect the new order
  - Decision: the rule for reading older formats is stated once, in `systemic-refactoring.md`. It
    covers specifications too, so an `r1` written with "Why" can still be built.
  - Decision: the practice project in `implement-loop-runs-a-refactoring` keeps the old format.
  - Gap: no eval checks whether an agent reads an old saved idea correctly.
- [x] 3. Keep progress notes short
  - Decision: each note is one line under its item, and starts with `Surprise:`, `Decision:` or `Gap:`.
  - Decision: units that were built are no longer listed. The units remaining still are.
  - Surprise: the progress example in `specification-structure.md` had `## Acceptance` where the rule
    asks for `### Acceptance`. It is corrected.
  - Gap: no eval case covers progress notes. Add one, or say in the PR that they aren't covered.
- [x] 4. Add the new writing rules and examples
  - Surprise: an earlier change (#119) had moved the plan and refactoring examples out of
    `language.md`, so that skills load less, and a check kept them out. AC3 asks for them back, so the
    check now requires them. Every skill loads about 60 more lines.
  - Decision: "Simple beats short" replaces "Use short sentences". "Say who does what" and "Use
    everyday names" replace "Use concrete words".
  - Decision: the refactoring example shows only the problem and the change.
- [x] 5. Try the new style and release it
  - Decision: the three matching evals ran once each, for $4.48, and recorded nothing. With aido,
    `plan-writes-readable-items` and `plan-writes-a-readable-finding` passed.
  - Gap: `implement-review-records-refactorings` still fails its readability check, as it did on
    6.11.0. The agent used the new order. The runner doesn't save the judge's reasons.
  - Gap: one run per case is a hint, not proof. The model is also newer than in the recorded results.
  - Surprise: a run without aido can find and use the aido installed on the machine. This happened in
    `implement-review-records-refactorings`, so its result without aido can't be trusted.
- [x] r1. Describe the note format next to the other Progress formats
  - Decision: the format has its own section, "Notes in Progress", in `specification-structure.md`. A
    free check fails if a skill or another guideline defines it too.
  - Decision: a criterion that is `deferred` or `unchecked` gets no `Gap:` note as well.
  - Gap: no eval checks whether an agent keeps a mode change out of its notes.
- [x] r2. Ask for simple sentences everywhere
  - Decision: `tests/skills.sh` now holds the wording of both lines, because no check covered them.
  - Gap: no eval measures whether the new wording changes what an agent writes.

The final design review ran and recorded r1, r2.

### Acceptance

- AC1: met — the phrase check `**Simple beats short.** Two easy sentences are better than one dense one` in `tests/skills.sh`
- AC2: met — the phrase checks `**Say who does what.**` and `**Use everyday names**, not abstract ones` in `tests/skills.sh`
- AC3: met — `language.md shows a plan item, a refactoring and a progress note before and after, in their formats` in `tests/skills.sh`
- AC4: met — `every example plan item explains the change first and ends with its criteria, mode and layers` in `tests/skills.sh`
- AC5: met — the same check, and the phrase check `The reason for the mode is in plain words`, in `tests/skills.sh`
- AC6: met — `every example refactoring starts with the problem, then the change, in the notes, the specification and saved ideas` and `the example question about a refactoring shows the problem, then the change` in `tests/skills.sh`
- AC7: met — the phrase checks for reading older formats in `systemic-refactoring.md` and `/aido:1-plan`, in `tests/skills.sh`
- AC8: met — `the example progress notes only a surprise, a decision or a gap, then the results under ### Acceptance`, and the phrase checks for "What Progress Records", in `tests/skills.sh`
- AC9: met — confirmed by the user: a sample plan item, refactoring and progress note, shown in full
