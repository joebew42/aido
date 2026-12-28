# The Specification Structure

Every skill that writes a specification uses this structure, and every skill that reads one relies
on it. Skills point here rather than restating it.

## Contents

- The Template
- Acceptance Criteria
- Alignment Decisions
- Design Decision
- Plan Items
- Design Notes
- Refactorings
- Acceptance in Progress
- Items in Progress
- Modes and Slices in Progress
- Notes in Progress
- Specifications Without Acceptance Criteria

## The Template

```markdown
# <descriptive title>

> Working specification for this branch. Remove it before merging: revert the `docs: feature specification` commit.

GitHub Issue: <issue URL>   (or omit)

## Context

<why the change is needed — the technical or product situation that calls for it>

## Intent

<what the change must achieve — not how>

## Out of scope

<what it deliberately does not do>

## Acceptance criteria

- AC1: When <trigger>, <what happens>.
- AC2 (manual): <one statement only a person can confirm>

## Alignment decisions

<added only when the engineer proceeds despite a significant misalignment>

## Design decision

<added before planning, when the user approves a design>

## Plan

<added by planning>

## Design notes

<added by planning, when the enabling refactoring analysis ran>

## Refactorings

<added by implementation, when the user accepts a refactoring>

## Progress

<added by implementation>
```

**The marker line**, the quote under the title, tells any reader, aido user or not, that the file is
a working spec to remove before merging. Every spec has it, word for word, once. A spec written outside
the root of the host repository has none: it belongs to the repository. A spec written before the
marker line existed has none either, and stays valid.

**The issue link**, the `GitHub Issue:` line, holds the issue's own URL, copied from
`gh issue view <NUMBER> --json url --jq .url`, never put together by hand.

**The specification states what and why, never how.** Context, Intent, Out of scope and Acceptance
criteria are approved before any planning. How the change is built belongs to `## Plan` and
`## Design notes`. The one exception is `## Design decision`: a design the user approved before
planning, which the plan follows. A skill may add its own lines and sections after the title, such as
where the original work came from. The required sections keep their names and order.

**The specification is quick to read.** It follows `language.md`. Context and Intent aim for about 3
sentences each, and may run over when the content needs it. File names and symbols stay in the plan,
unless a criterion is about that file.

## Acceptance Criteria

- number them `AC1`, `AC2`, … in order. An ID is never renumbered or reused, even when a criterion
  is changed or deferred: other sections and the commit history refer to it
- each one is a single, specific statement that can be checked: a behaviour, not a task
- one with a trigger uses a when/then shape: `AC1: When a task is completed, it moves to the Done
  list.` One with no trigger is one plain sentence: `AC2 (manual): The Done list is easy to scan.`
- aim for about 20 words. Go over only when the criterion would otherwise stop being checkable
- one an automated test can check is **automatable**, with no marker. One only a person can confirm,
  such as documentation that reads well, is **manual**, marked `(manual)` after its ID
- group a long list under short plain-text labels. The numbering stays continuous
- **contradictory criteria** — two criteria contradict when they demand different results for the
  same input, even if neither names it: `AC1: When a task is overdue, it shows in red.` and
  `AC3: When a task is completed, it shows in grey.` clash for a completed task that is overdue. An
  approved list holds none. Only the user settles one, by choosing which result holds. The affected
  criteria are then reworded to agree, keeping their IDs
- in a specification split into phases, a phase carries only the criteria it delivers, with their
  original IDs

## Alignment Decisions

`## Alignment decisions` records each significant misalignment (see `repository-alignment.md`) the
engineer chose to proceed with, one line each, so later checks don't raise it again:

- `<the conflict, with the file that shows it> — proceeding because <the engineer's reason>`

## Design Decision

`## Design decision` records the design the user approved after weighing competing proposals.
It states the alternatives considered, the chosen approach and why, the accepted trade-offs and
risks, and when to revisit it. It names the approach, not the files or symbols: those stay in the
plan.

```markdown
## Design decision

- **Alternatives:** a reminder per task, scheduled when the task is saved; one daily job that finds
  the tasks due
- **Chosen:** one daily job, because the tasks already know their due date, and nothing new is stored
- **Trade-offs and risks:** a reminder can arrive up to a day early; a large list makes the job slow
- **Revisit when:** users ask for reminders at a time of day
```

In a feature split into phases, the main specification holds the whole decision. A phase draft keeps
the four fields, each cut to what that phase builds. When the decision can't be split by phase, the
phase draft copies it whole.

## Plan Items

A person approving the plan understands each item on first read, as `language.md` describes. Each item
in `## Plan` has three parts, in this order:

1. **the title**, alone on its line. It says what the item does, in everyday words
2. **the explanation**, as a few short lines, one idea each
3. **the last line**, which holds what the skills need

These rules apply to the plan of a feature or a phase. The phases of a main plan, written by
`/aido:multi-phase-plan`, have no last line. They only name the criteria they deliver, in parentheses
after the title, e.g. `1. **Share a list** (AC1, AC3)`.

The explanation:

- each item opens with a plain explanation of what changes, before any criterion, mode or layer
- it names a file or symbol only when the item depends on it, such as the code a refactoring moves
- it lists no tests to update, helper names or line numbers. The implementer finds them in the code
- an outside-in item lists its slices here, in order, with any guard such as authorization in the
  first slice

Each item ends with one line of its own, in italics: its criteria, its mode with the reason, and its
layers, separated by `·`:

- **criteria** — the ones the item serves. Every criterion is served by at least one item. An enabling
  refactoring serves none, and says `(enabling)` instead
- **mode** — every feature item, meaning any item not marked `(enabling)`, names one, as "The Modes" in
  `tdd.md` defines them. An enabling refactoring has none
- **layers** — domain, application service or infrastructure, as "Architecture" in `code-standards.md`
  defines them

The reason for the mode is in plain words, such as "inside-out, because it works like adding a
task". It still gives what the mode needs:

- `inside-out` cites the existing code or known contract it conforms to
- `outside-in` names its unknown
- `in-unit` names the unknown logic

The order of the items:

- enabling refactorings come first, each as its own `refactor:` item
- the rest is ordered by dependency: an outside-in item comes before any inside-out item relying on
  the contract it discovers. Otherwise the order is inside-out: domain → application → infrastructure,
  with what inner code calls out to before what calls in

```markdown
1. **refactor: keep reading and writing tasks in one place**
   - The code that reads and writes tasks moves out of `add_task` in `lib/tasks.sh`, into one place.
   - Nothing changes for the user.

   *(enabling) · infrastructure*

2. **Complete a task**
   - A user can mark an open task as done, with a new `complete` command.
   - A task that is already done is refused.

   *AC1 · inside-out, because it works like adding a task, in `add_task` in `lib/tasks.sh` · domain,
   application, infrastructure*

3. **Send completed tasks to the calendar**
   - When a user completes a task, their calendar provider is told.
   - Slice 1: a completed task reaches the provider, if the user is allowed to send it.
   - Slice 2: when the provider refuses the task, the user is told.

   *AC2, AC3 · outside-in, because nobody has seen how the provider reports errors · application,
   infrastructure*

4. **Repeat a task every month**
   - A task can come back a month after it is due.

   *AC4 · in-unit, because nobody has decided what happens at the end of a short month · domain*
```

## Design Notes

Planning adds `## Design notes` after `## Plan` when the enabling refactoring analysis ran. Its seven
answers say what the build must respect. `/aido:2-implement` and `/aido:verify` check them against
what was built:

```markdown
## Design notes

- **Where it belongs:** …
- **Existing behaviour and abstractions to reuse:** …
- **Boundaries that must hold:** …
- **Other modules or consumers affected:** …
- **Enabling refactorings (planned):** …
- **Deferred:** …
- **Open questions:** …
```

A person approving the plan understands each answer on first read, as `language.md` describes:

- each answer opens with one plain sentence saying what it means for the change, before any file or
  symbol
- a few short lines may follow, one idea each
- it names a file or symbol only when the build depends on it, such as the code to reuse or the
  contract to keep, as `path` — `Symbol`
- it lists no tests to update, test helpers, method signatures or line numbers. The implementer finds
  them in the code
- an answer with nothing to say reads `none`

A deferred finding listed in the notes still states every field, as **What every finding states** in
`systemic-refactoring.md` describes.

```markdown
## Design notes

- **Where it belongs:** completing is a rule of the task, so it sits next to adding a task.
  `lib/tasks.sh` — `add_task`
- **Existing behaviour and abstractions to reuse:** tasks are written in one place after item 1, and
  completing writes through it too. `lib/tasks.sh` — `write_tasks`
- **Boundaries that must hold:** the command line passes the task on and decides nothing.
- **Other modules or consumers affected:** listing shows each task's status. `lib/tasks.sh` —
  `list_tasks`
- **Enabling refactorings (planned):** item 1, which moves reading and writing tasks into one place
- **Deferred:** none
- **Open questions:** none
```

## Refactorings

`## Refactorings` holds the refactorings the user accepted during implementation. They are built
later, like plan items:

- each one has a code, `r1`, `r2`, …, in the order they are recorded. A refactoring's code is never
  renumbered or reused, like a criterion's ID
- each one keeps every field under **What every finding states** in `systemic-refactoring.md`
- each one is a `refactor:` item: it serves no criterion and has no mode. It is done once its line is
  ticked, as "Items in Progress" describes
- refactorings found by planning stay plan items, marked `(enabling)`, with no `r` code

```markdown
## r1. <title>

- **Problem:** …
- **Change:** …
- **Where:** `lib/tasks.sh` — `add_task`
- **Confidence:** high
- **Risk:** …
```

## Acceptance in Progress

`## Progress` records each criterion that has been checked, one line each:

- `AC1: met — <test that covers it>`
- `AC2: met — confirmed by the user: <what was shown>`
- `AC3: changed — <what changed and why>` (the criterion in `## Acceptance criteria` is updated too)
- `AC4: deferred — <why>`
- `AC5: unchecked` — its plan items are not done yet

These lines go under a `### Acceptance` heading, the last heading in `## Progress`. They come after
the items and everything else, so they don't read as part of the last item:

```markdown
## Progress

- [x] 1. complete a task
  - Decision: completing a task twice keeps the first completion date.

### Acceptance

- AC1: met — `completing a task moves it to the Done list`
- AC2: unchecked
```

A specification no implementing session has recorded progress for has no `### Acceptance` heading.
Once one has, every criterion has a line there, `unchecked` until it is checked.

## Items in Progress

`## Progress` ticks each item that is done, plan item or refactoring alike, on one line with its code
and title. `/aido:2-implement` reads these lines to know what is left:

- `- [x] <code>. <title>`, such as `- [x] 3. list the open tasks` or `- [x] r1. <title>`

An item is done only when its line is ticked. An item not done yet has no line, or an unticked one:
`- [ ] 4. <title>`.

## Modes and Slices in Progress

`## Progress` records what was built where it differs from, or adds to, the plan.
`/aido:3-organize-commits` shapes the history from it:

- `Item 3 mode changed: outside-in → inside-out — <why>`
- `Item 3 slices built: <slice>; <slice>`

## Notes in Progress

A note in `## Progress` is one line under the item it belongs to, starting with one of three labels:

- `Surprise: <what turned out different>`
- `Decision: <what was chosen>`
- `Gap: <what is left undone, untested or unchecked>`

A mode change, the slices built and a criterion's result keep their own lines, and are never written
as notes. A skill that looks for those lines would miss them in a note. So a criterion that is
`deferred` or `unchecked` gets no `Gap:` note as well.

## Specifications Without Acceptance Criteria

A specification approved before this structure existed may have no `## Acceptance criteria` section,
or criteria without `AC` numbers. Skills then verify the plan alone, check no criteria, and ask
nothing about them.
