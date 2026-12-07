# Cut what aido spends on work the agent already does, and make the evals cheaper

> Working specification for this branch. Remove it before merging: revert the `docs: feature specification` commit.

GitHub Issue: https://github.com/joebew42/aido/issues/123

## Context

The full eval round on plugin version 6.10.0 (#122) cost about $86, more than double the $40 that
`docs/evals.md` gives. Runs with aido cost $66 of it, and the `implement-*` cases $46. An
`implement-*` run costs about $1.10 with aido and $0.20 without. These runs take 5–10 more turns
with aido, and several hit the 30-turn limit.

aido scores higher than plain Claude Code in 22 of the 35 recorded cases, and ties in the other 13.
Its lead is in process: asking instead of guessing, recording progress, handing off, the shape of
plans and findings, and testing inner units. Where plain Claude Code already does as well, aido still
pays its full cost. `/aido:2-implement` loads about 14,000 words of instructions before any work.

The evals pay for work that tells nothing new:
- runs without aido, which no aido change affects
- three runs in each arm of cases that pass in both
- runs a check can't pass
- `implement-*` runs that stop at the turn limit

A run without aido that used no working Bash command is dropped as a broken environment, so one case
has no result.

## Intent

Make a full eval round cost about $40–45 instead of $86, and let a change to one skill pay only for
its own cases. Make aido load only the guidance a session uses. Drop guidance for what the agent
already does unasked, so runs with aido take fewer turns and cost less. Keep every rule that no eval
yet shows to be redundant.

## Out of scope

- paid runs to measure the cuts to the skills or the redesigned cases, except the rerun in AC16 and
  the judge regrade in AC24. The next full round measures them
- running a full round in this work
- cutting the rules of `testing-principles.md`, the comment rules and the Dependency Rule in
  `code-standards.md`, and `systemic-refactoring.md`. No eval covers them yet
- stopping a run at the agent's first question, or at its first commit. No case yet needs only its
  first commit
- choosing the cases to run from a git diff. `--case` already selects them
- loading guidelines later in a session that builds. It needs them before its first unit anyway
- shortening how `/aido:verify` judges a test. Most of its rules have no case, and it saves little
- dropping the red flags of the test-driven cycle. With its rules kept, almost nothing would go

## Acceptance criteria

The evals:

- AC1: When a case's runs without aido were recorded with the model its runs with aido report, and
  unchanged case files, including the shared scripts it uses, the round reuses them instead of
  running that arm again.
- AC2: When the model or any of a case's files change, the round runs that case without aido again.
- AC3: When asked to, the round runs the arm without aido again even when its recorded results could
  be reused.
- AC4: When a case is marked in its `case.yaml` as tied between the arms on every check, a round runs it once, with
  aido only, and keeps its recorded results.
- AC5: When asked for a full round, the round runs the cases marked as tied in full,
  and records them.
- AC6: When an organized history adds the already-completed guard together with the application code,
  before the entry point, the inside-out history check passes.
- AC7: When a run without aido had no environment failure but no working Bash command, it is graded
  on its checks instead of marked `INVALID`.
- AC8: The `implement-*` cases now limited to 30 turns get a higher turn limit.
- AC9: dropped — moved to Out of scope, since no case yet needs only the agent's first commit.
- AC10 (manual): `docs/evals.md` gives the cost of a full round, counting the judge, says to run only the changed skill's
  cases for a change to one skill, and keeps the full round for a new model or a big release.
  `AGENTS.md` agrees.

The skills:

- AC11: In loop mode, the orchestrator doesn't load `code-standards.md`, `tdd.md` or
  `testing-principles.md`. Each child still loads them before building its item.
- AC12: Each skill loads the organizing and PR rules of `git-workflow.md` only if it organizes
  commits, opens a PR or handles its review.
- AC13: The test-driven cycle in `tdd.md` keeps only: starting from green, testing inner units, no
  hardcoded value to pass a test, no behaviour no test demands, running the relevant tests after
  every change, seeing a new test fail without the production change, and a short REFACTOR step.
- AC14: dropped — moved to Out of scope, since the kept cycle rules leave almost no red flag to drop.
- AC15: dropped — moved to Out of scope, since no eval shows most of verify's test rules redundant.
- AC16 (manual): `implement-grows-an-inside-out-item-by-layer` and
  `implement-connects-the-slice-early` are rerun with the higher turn limit, after asking, as the
  only paid run of agents in this work.
- AC17: When the rerun's order checks, not cut off, score no higher than the recorded runs without
  aido, the build-order lines go: connecting a slice before edge cases, and domain before entry point.
  Otherwise they stay.
- AC18 (manual): The saved transcripts and checks of `implement-offers-to-organize` show whether
  the instruction or the check is wrong, and that one is fixed.
- AC19: The rules of `testing-principles.md`, the comment rules and the Dependency Rule in
  `code-standards.md`, and `systemic-refactoring.md` are unchanged. Only when they load may change.
- AC20: The rule that a slice is finished only when every unit it added has its own tests stays.

The eval runs and the judge:

- AC21: When an arm's two runs of a case agree on every check, and with its recorded result, the
  round records them without a third run. Otherwise it runs a third.
- AC22: When the first two judge votes on a check agree, no third vote is asked.
- AC23: A run's cost, and the round's total, include the judge sessions that graded it.
- AC24 (manual): The saved runs on this machine are regraded with Haiku, after asking. When every
  verdict matches Sonnet's, the judge uses Haiku.
- AC25: The four costliest `implement-*` cases get smaller tasks that keep every check.

## Plan

1. **refactor: one place decides each case's runs** (enabling) — a single function says which arms
   of each case run and how many times. The round builds its jobs from it, and recording checks the
   runs against it. Touches the eval runner: `tests/evals.py` — `run_round`, `recordable`,
   `update_report`, `regrade`
2. **refactor: a round's summary states its runs per arm** (enabling) — regrading reads that figure
   instead of dividing total runs by arms and cases. Older summaries fall back to the division.
   Touches the eval runner: `tests/evals.py` — `regrade`, `run_round`
3. **refactor: a run stops when its case says it is settled** (enabling) — the order check becomes one
   way for a case to be settled, so a later stop rule plugs in without a second switch. Order cases
   stop and report cost as now. Touches the eval runner: `tests/evals.py` — `run_agent`, `run_case`,
   `OrderWatch`
4. **refactor: the rule for committing `SPEC.md` leaves the organizing rules** (enabling) — "Special
   Cases" moves out of "Commit Organization Strategy" in `git-workflow.md`, next to the commit rules
   every skill uses. Every reference keeps its section name. Touches guidelines
5. **accept the guard with the application code** (AC6) — the inside-out history check passes when
   the already-completed guard comes in the same commit as the application code, before the entry
   point. inside-out: follows `in_order` and `history_is_slice_shaped` in
   `plugins/aido/evals/organize-history-checks.sh`. Touches the eval checks
   - the acceptance tests must still come after the code
   - a new free test builds both histories, since no test covers this script yet
6. **grade a run without aido that had no working Bash command** (AC7) — such a run is graded on its
   checks unless the environment failed. The arm with aido keeps today's rule. inside-out: follows
   `problems` in `tests/evals.py`, which already knows the arm. Touches the eval runner
7. **judge with fewer votes, and count its cost** (AC22, AC23) — a third judge vote is asked only
   when the first two disagree, and each judge session's cost is added to its run. inside-out:
   follows `grade_llm` and the cost field of `run_case` in `tests/evals.py`. Touches the eval runner
8. **fingerprint a case's files** (AC1, AC2) — each case gets a fingerprint of its folder and every
   script its fixture sources, followed through borrowed fixtures. in-unit: how to follow the sourcing
   lines is unsettled. Touches the eval runner
   - a free check fails when a fixture sources a script in a form the runner can't follow
   - the 35 recorded results get fingerprints of today's case files, which are unchanged since #122
9. **reuse the results without aido** (AC1, AC2, AC3) — the arm without aido runs only when no
   recorded result has the same fingerprint and model. outside-in: how a second pass of runs fits the
   concurrent round is unknown. Touches the eval runner
   - slice 1: a case with a matching fingerprint skips that arm, and its record keeps the reused
     figures, showing when each arm was recorded
   - slice 2: when the model the runs with aido report differs from the recorded one, the arm without
     aido runs after all
   - slice 3: a new option runs the arm without aido again regardless
   - a `--baseline` round still runs both arms
10. **run twice, and a third time when a check splits** (AC21) — each arm runs a case twice, and a
    third run follows only when a check splits or differs from the recorded result. Two agreeing
    runs are enough to record. inside-out: follows item 1's plan of runs and the later runs item 9
    adds. Touches the eval runner
    - a reused arm keeps its recorded figures, and a case run with aido only still runs once
11. **run cases tied between the arms with aido only** (AC4, AC5) — a `case.yaml` mark under
    `context:` makes a round run the case once with aido and keep its record. A new full-round option
    runs it in full and records it. inside-out: follows item 1 and the `context:` keys `parse_mapping`
    already reads. Touches the eval runner, and the seven cases that pass in both arms. The three tied
    cases this work changes get no mark until a full round shows they still tie
12. **raise the turn limit of the `implement-*` cases at 30** (AC8) — the four cases limited to 30
    turns get 50. inside-out: follows the `max_turns` key in each `prompt.md`. Touches eval cases
13. **document the cheaper rounds** (AC10, AC21, AC22, AC23) — `docs/evals.md` gives the cost of a full round from #122,
    says to run the changed skill's cases with `--case`, keeps the full round for a new model or a big
    release, and explains reuse, aido-only cases, two runs with a third on a split, the judge's votes
    and cost, forcing a rerun after a runner or judge change, and the new meaning of `INVALID`. `AGENTS.md` agrees, and `plugin.json` gets a minor version bump.
    inside-out: follows the tables and option list in `docs/evals.md`. Touches docs
14. **load only the guidance a session uses** (AC11, AC12, AC19) — the loop's orchestrator skips
    the building guidelines, which each child loads in its own Step 0. Each skill that doesn't
    organize commits, open a PR or handle its review loads only the `git-workflow.md` sections it
    uses. No rule changes. inside-out: follows Step 0 and "Child Mode" in `/aido:2-implement`, and
    the section load of "Comments" in `/aido:3-organize-commits`. Touches skills
    - the orchestrator still reads what the final design review's brief copies, when that review runs
15. **rerun the two order cases** (AC16) — after asking, rerun `implement-grows-an-inside-out-item-by-layer`
    and `implement-connects-the-slice-early` with the higher limit, the only paid run of agents, about $10–15.
    in-unit: the unknown is whether the guidance fails or the runs were cut off. Touches nothing in
    the repository
16. **shrink the test-driven cycle** (AC13, AC19) — `tdd.md` keeps the seven rules AC13 names, and
    drops what `code-standards.md` and `git-workflow.md` already say. inside-out: follows "The
    Test-Driven Cycle" in `tdd.md`, whose section names stay. Touches guidelines
17. **settle each mode's build order** (AC17, AC20) — from the rerun in item 15, the build-order lines
    in `/aido:2-implement` and `tdd.md` go or stay. The rule for a finished slice stays, and so do the
    modes in planning. inside-out: follows "Work in the Item's Mode" in `/aido:2-implement` and "The
    Modes" in `tdd.md`. Touches skills and guidelines
18. **fix the offer to organize** (AC18) — the saved transcripts and checks of
    `implement-offers-to-organize` show whether the instruction or the check is wrong, and that one is
    fixed. in-unit: the cause is unknown. Touches a skill or an eval case

19. **try a cheaper judge** (AC24) — after asking, the saved runs are regraded with Haiku, and the
    judge switches only if every verdict matches Sonnet's. in-unit: the unknown is whether Haiku
    judges the rubrics the same. Touches the eval runner
20. **give the costliest `implement-*` cases smaller tasks** (AC25) — `implement-respects-a-hidden-helper`,
    `implement-finishes-the-feature`, `implement-grows-an-inside-out-item-by-layer` and
    `implement-connects-the-slice-early` build less, and keep every check. It comes after the rerun
    and item 17, which compare against the old cases. in-unit: the unknown is how small a task still
    lets each check tell the arms apart. Touches eval cases
    - no paid run checks them: the next full round shows whether they still separate the arms
AC9, AC14 and AC15 are dropped, so no item serves them.

## Design notes

- **Where it belongs:** every eval change fits a place the runner already has, and the skill changes
  edit existing skills and guidelines.
  - which arms run, and what is recorded: `tests/evals.py` — `run_round`, `recordable`,
    `update_report`
  - the new `case.yaml` marks sit under `context:`, beside `test_command`
- **Existing behaviour and abstractions to reuse:** most of what the change needs exists.
  - `parse_mapping` already reads booleans and keys under `context:`
  - `recordable` already refuses fewer than 3 runs, so a case run once keeps its record
  - `update_report` already merges into the last report, which is where reused figures are kept
  - skills already load a guideline late, or only one section of it
- **Boundaries that must hold:** the guidelines AC19 protects keep their file and section names.
  - `systemic-refactoring.md` names `code-standards.md` and its "Architecture", "Code Quality" and
    "The Dependency Rule", and opens with "The REFACTOR step"
  - `tests/skills.sh` checks every quoted section reference, and that three rules appear only in
    `git-workflow.md`
  - only the arm without aido is reused. A `--baseline` round runs both arms
- **Other modules or consumers affected:** the report and the docs describe runs in ways this changes.
  - `tests/evals.py` — `render_report` writes one "Recorded …" line per case, which must show a
    reused arm's date
  - `docs/evals.md` explains `stopped early` and `INVALID`, and gives $40 and `--max-cost-usd 50`
  - editing `organize-history-checks.sh` and four `prompt.md` files changes those cases'
    fingerprints, so their arm without aido runs again next round, as AC2 asks
- **Enabling refactorings (planned):** items 1 to 4.
- **Deferred:** none
- **Open questions:** none

## Progress

- [x] 1. refactor: one place decides each case's runs
  - `planned_runs` in `tests/evals.py` returns each case's runs per arm
  - `planned_jobs` builds the round's jobs from that plan, taking turns between arms as before
  - `recordable` checks a case's runs against its plan; `update_report` and `regrade` take the plans
  - a recorded case's `runs_per_arm` is the measured arm's planned count, today equal to `--runs`
- units remaining: plan items 2 to 20

### Acceptance

- AC1: unchecked
- AC2: unchecked
- AC3: unchecked
- AC4: unchecked
- AC5: unchecked
- AC6: unchecked
- AC7: unchecked
- AC8: unchecked
- AC10: unchecked
- AC11: unchecked
- AC12: unchecked
- AC13: unchecked
- AC16: unchecked
- AC17: unchecked
- AC18: unchecked
- AC19: unchecked
- AC20: unchecked
- AC21: unchecked
- AC22: unchecked
- AC23: unchecked
- AC24: unchecked
- AC25: unchecked
