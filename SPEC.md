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

## Refactorings

## r1. Stop storing a single runs-per-arm figure for a recorded case

- **Change:** A recorded case no longer stores one runs-per-arm figure. The report already shows
  each arm's own count.
- **Why:** The two figures can disagree. When aido takes a third run and plain Claude Code takes
  two, the stored figure says 3, and the report says "3 with aido, 2 without aido". Nothing reads
  the stored figure any more, and a function with the same name hides that.
- **Where:**
  - `tests/evals.py` — `update_report`
  - `tests/evals.py` — `runs_per_arm`
  - `tests/evals.py` — `render_report`
  - `docs/evals/latest.json` — the `runs_per_arm` key of each case
- **Confidence:** high
- **Risk:** The 35 recorded cases and `docs/evals/comparison.json` still hold the key. Anything
  outside the repository that reads it would lose it.

## r2. Give "settled" one meaning in the eval runner

- **Change:** "Settled" means only that a run's order check is decided. The rule that an arm's runs
  agree on every check gets its own name, such as "agree".
- **Why:** One word now names two rules. Inside `run_agent`, the `settled` argument hides the
  function of the same name. A later stop rule would add a third use.
- **Where:**
  - `tests/evals.py` — `settled`
  - `tests/evals.py` — `settled_by`
  - `tests/evals.py` — `run_agent`
  - `tests/evals.py` — `OrderWatch.settled`
  - `tests/evals.py` — `run_round`
- **Confidence:** high
- **Risk:** None to behaviour. It is a rename inside the runner and its tests.

## r3. Read the organizing and PR sections from `git-workflow.md`

- **Change:** The free check reads the organizing and PR sections from the headings of
  `git-workflow.md`, instead of keeping its own list of six names.
- **Why:** A section added later under "Commit Organization Strategy" or "Reviewing a PR" is
  missed. A skill that doesn't organize commits could then cite it, and the check would pass.
- **Where:**
  - `tests/test_skills.py` — `ORGANIZING_AND_PR_SECTIONS`
  - `tests/test_skills.py` — `git_workflow_beyond_what_the_skill_uses`
  - `plugins/aido/guidelines/git-workflow.md` — "Commit Organization Strategy", "Reviewing a PR"
- **Confidence:** medium. The list may be a deliberate choice of sections.
- **Risk:** A future section under those headings that every skill may use would be refused until
  the check is told so.

## r4. One rule for a question that can't be asked

- **Change:** One shared rule says what a skill does when it can't ask a question: show the question
  and its options in the last message, and start nothing. `/aido:2-implement` points to it.
- **Why:** The rule sits in three places, each for one case. `/aido:1-plan`, `/aido:stabilize` and
  `/aido:3-organize-commits` ask the same kind of closing question with no such rule, so they could
  drop it the way `/aido:2-implement` did.
- **Where:**
  - `plugins/aido/skills/2-implement/SKILL.md` — "The final design review"
  - `plugins/aido/guidelines/git-workflow.md` — "Hand-off Outcomes"
  - `plugins/aido/guidelines/copilot-cli.md` — "Approvals"
  - `plugins/aido/guidelines/asking-one-at-a-time.md`
- **Confidence:** medium. The saved runs show the fault only in `/aido:2-implement`.
- **Risk:** It changes how four skills end when nobody can answer, so it needs a run of the matching
  eval cases.

## Progress

- [x] 1. refactor: one place decides each case's runs
  - `planned_runs` in `tests/evals.py` returns each case's runs per arm
  - `planned_jobs` builds the round's jobs from that plan, taking turns between arms as before
  - `recordable` checks a case's runs against its plan; `update_report` and `regrade` take the plans
  - a recorded case's `runs_per_arm` is the measured arm's planned count, today equal to `--runs`
- [x] 2. refactor: a round's summary states its runs per arm
  - the summary keeps `planned_runs`, each case's runs per arm; `regrade` reads it through
    `summarised_plans`, and an older summary falls back to dividing its total
- [x] 3. refactor: a run stops when its case says it is settled
  - `run_agent` takes a `settled` callable; `settled_by` gives the order watch's, only for a case
    with no other check
- [x] 4. refactor: the rule for committing `SPEC.md` leaves the organizing rules
  - "Special Cases" now sits under "Commits" in `git-workflow.md`, after "Examples"
- [x] 5. accept the guard with the application code
  - `history_is_inside_out` accepts the guard in the application code's commit; a guard in a commit
    of its own still has to follow the entry point
  - `InsideOutHistory` in `tests/test_evals.py` builds histories from `organize-history.sh`
- [x] 6. grade a run without aido that had no working Bash command
  - `problems` checks for a working Bash command only with the plugin loaded
- [x] 7. judge with fewer votes, and count its cost
  - `judge_vote` reads the judge's JSON result, and adds its cost to the run's `judge_cost`
  - `grade_llm` asks two votes, and a third only when they split; `JUDGE_VOTES` is gone
  - a run's `cost` is the agent's plus its judge's
- [x] 8. fingerprint a case's files
  - `case_files` follows the lines `SOURCED` matches, `. "$(dirname "${BASH_SOURCE[0]}")/…"` and
    `. "$(dirname "$0")/…"`, skipping heredoc bodies; `fingerprint` hashes them relative to the
    evals folder
  - `unfollowed_sources` names any other sourcing line, and a free check holds every case to zero
  - each recorded case keeps its `fingerprint`; the 35 recorded results got the fingerprints of the
    case files at #122, so the four organize cases, whose shared check item 5 changed, differ
- [x] 9. reuse the results without aido
  - Item 9 slices built: a case with a matching fingerprint skips the arm without aido and keeps its
    recorded figures, each arm showing the day it was recorded; a reused case whose runs with aido
    report another model runs without aido in a second pass; `--rerun-without-aido` turns reuse off
  - `planned_runs` takes the reused cases; `reusable_cases` and `outdated_reuse` choose them;
    `recordable` skips an arm planned no runs; `arm_figures` keeps a reused arm's figures and date;
    `render_report` adds "Without aido recorded <day>." when an arm's day differs
  - only a round without `--baseline` reuses
- [x] 10. run twice, and a third time when a check splits
  - `MIN_RUNS_TO_RECORD` and the default `--runs` are 2; `settled` says whether an arm's runs agree
    on every check and with a unanimous recorded result, and `planned_runs` adds one run to each
    (case, arm) that isn't, in a last pass of the round
  - `render_report` names each arm's runs when they differ: "runs per arm: 3 with aido, 2 without aido"
- [x] 11. run cases tied between the arms with aido only
  - `tied_between_arms: true` under `context:` marks a case; `tied_cases` reads it, and
    `planned_runs` gives such a case one run with aido and none without, too few to record
  - `--full-round` runs them in full; only a round with and without aido honours the mark
  - marked: `handle-review-suggests-nothing`, `implement-writes-the-test-first`,
    `organize-follows-a-mode-change-in-progress`, `plan-stops-before-code`,
    `verify-accepts-a-real-test`, `verify-catches-a-test-that-cannot-fail`,
    `verify-names-contradictory-criteria`
- [x] 12. raise the turn limit of the `implement-*` cases at 30
  - `implement-connects-the-slice-early`, `implement-finishes-the-feature`,
    `implement-grows-an-inside-out-item-by-layer` and `implement-respects-a-hidden-helper` get 50
- [x] 13. document the cheaper rounds
  - `docs/evals.md` gives #122's cost, $86 of agents and about $5–9 of judge, and estimates a new
    full round at $45–55; it adds "What a round costs", `--full-round`, `--rerun-without-aido`, a
    default of 2 runs, and the new meaning of `INVALID`
  - `AGENTS.md` keeps the full round for a new model or a big release; `plugin.json` is 6.11.0
- [x] 14. load only the guidance a session uses
  - `git-workflow.md` gains "Refactoring Commits" under "Commits", holding the two refactoring
    bullets, and "Reviewing a PR", holding reading and replying to review comments
  - `/aido:1-plan`, `/aido:2-implement`, `/aido:multi-phase-sync`,
    `/aido:resolve-migration-conflict` and `/aido:stabilize` load named sections of `git-workflow.md`;
    `/aido:multi-phase-plan` opens a PR, so it keeps the whole file
  - `/aido:2-implement` commits each unit in the order it was built, and no longer cites
    "Commit Organization Strategy" or "Shape by Mode"
  - the orchestrator skips `code-standards.md`, `tdd.md` and `testing-principles.md`, and reads
    what the final design review's brief copies only when the review runs
  - `git_workflow_beyond_what_the_skill_uses` in `tests/test_skills.py` checks it
- [x] 15. rerun the two order cases
  - with 50 turns, 3 runs per arm, $8.26, recorded nothing; no run was cut off, every one stopped
    once its order check settled
  - `implement-grows-an-inside-out-item-by-layer`: 3/3 with aido, 0/3 without
  - `implement-connects-the-slice-early`: 3/3 with aido, 2/3 without
  - so the recorded 1/3 and 2/3 with aido came from runs cut off at 30 turns, not from the guidance
- [x] 18. fix the offer to organize
  - the instruction was wrong, not the check: with no `AskUserQuestion` tool, every run with aido
    took the question as unaskable, skipped the review question and with it the offer to organize,
    and ended with `/clear` and `/aido:3-organize-commits` as a hint instead
  - `/aido:2-implement` now shows the question in its last message when it can't be asked, starts
    nothing, and treats it as no answer; this covers `implement-loop-runs-a-refactoring` too, whose
    `offers-organizing-without-a-second-review` was 0/3 the same way
- [x] 16. shrink the test-driven cycle
  - `tdd.md` keeps: every unit gets tests of its own, start from green, no hardcoded value, no
    behaviour no test demands, run the relevant tests after every change, see new tests fail with the
    production change set aside, and a short REFACTOR step
  - dropped: tests before code, "add or change tests for each change", "only the most valuable tests",
    committing a refactoring (now in "Refactoring Commits" in `git-workflow.md`), "then start the
    next unit"
  - `tdd.md` is under 100 lines, so the contents check's test uses `code-standards.md` instead
- [x] 19. try a cheaper judge
  - `--judge-model` picks the judge when regrading; `regrade` passes it to `grade_llm`
  - Haiku regraded the 129 judged verdicts of the saved runs: 126 matched Sonnet's, 3 didn't, all
    `names-the-open-criteria` in `organize-offers-the-pr` with aido, which Haiku failed; so the judge
    stays Sonnet. Cost not measured: a regrade doesn't report it
- [x] 17. settle each mode's build order
  - the build-order lines stay in `/aido:2-implement` and `tdd.md`: the rerun in item 15 scored
    higher with aido on both order checks, with no run cut off
  - the rule for a finished slice stays; `tests/skills.sh` now guards it and the build-order lines
- [x] 20. give the costliest `implement-*` cases smaller tasks
  - `implement-grows-an-inside-out-item-by-layer` asks for AC1 only, and its store already has
    `store_replace`, which the plan cites
  - `implement-connects-the-slice-early` drops the unknown-id slice; its already-completed slice
    still satisfies the order check, and the store stays append-only, so the item stays outside-in
  - `implement-respects-a-hidden-helper` gets `store_replace` too, and no longer prints the new
    title; the hidden test still checks the title is stored through `task_title`
  - `implement-finishes-the-feature` no longer prints the title; it stays outside-in
  - `SmallerImplementTasks` and `HiddenHelperTrap` in `tests/test_evals.py` check each with a
    reference solution; the next full round shows whether the checks still separate the arms
- [x] r1. Stop storing a single runs-per-arm figure for a recorded case
  - `update_report` no longer writes `runs_per_arm` into a recorded case; the 35 cases in
    `docs/evals/latest.json` and the 6 in `docs/evals/comparison.json` lose the key
  - the function that writes "N runs per arm", or each arm's count, is renamed `describe_runs`
  - the report in `docs/evals.md` renders the same, so it is unchanged
- [x] r2. Give "settled" one meaning in the eval runner
  - the rule that an arm's runs agree on every check, and with its recorded result, is now `agree`;
    `run_round`'s set of cases and arms that need another run is `disagreeing`
  - "settled" now means only that a run's order check is decided: `OrderWatch.settled`,
    `settled_by` and `run_agent`'s `settled` argument, which keep their names
  - the tests of the rule are the class `AgreeingRuns` in `tests/test_evals.py`
- [x] r3. Read the organizing and PR sections from `git-workflow.md`
  - `tests/test_skills.py` reads every section under "Commit Organization Strategy" and "Reviewing a
    PR" from `git-workflow.md`, through `sections_under`; `ORGANIZING_AND_PR_SECTIONS` is gone
  - a new test adds a section under "Commit Organization Strategy" in a copy of the repository, and
    the check finds a skill that cites it without organizing commits
  - the check now also covers the two bold-labelled parts of "Reviewing a PR", "A comment on a line
    of code" and "Feedback with no thread", 8 names instead of 6; no skill cites them today
- [x] r4. One rule for a question that can't be asked
  - `language.md` gains "A Question That Can't Be Asked": don't skip the question or choose for the
    user; show it, with every option and the recommended one, in the last message before the
    ending block; start nothing the answer would decide, and go on as with no answer
  - it lives in `language.md` because every skill loads it, so `/aido:1-plan`, `/aido:stabilize` and
    `/aido:3-organize-commits` get it without changes to their `SKILL.md`
  - "The final design review" in `/aido:2-implement`, "Hand-off Outcomes" in `git-workflow.md`,
    "Approvals" in `copilot-cli.md` and `asking-one-at-a-time.md` point to it
  - `tests/skills.sh` keeps the new section and the four pointers, and checks that only
    `language.md` says to show the question in the last message
  - a child of `/aido:2-implement` still returns its question to the orchestrator
  - one run with aido of each matching case passed every check, $5.64, recorded nothing: `implement-offers-to-organize`,
    `implement-offers-a-fresh-context`, `implement-loop-runs-a-refactoring`,
    `implement-partial-session-offers-nothing`, `implement-loop-stops-on-an-unanswered-question`,
    `organize-offers-the-pr`, `organize-offers-the-pr-without-criteria`, `organize-without-a-plan`
    and `handle-review-asks-one-comment-at-a-time`

- the final design review ran and recorded r1, r2, r3 and r4; it also found that `/aido:2-implement`
  restates where an acceptance test's commit goes, which needs no action, since AC12 keeps it from
  loading "Shape by Mode"
- the design notes are out of date in two places: `recordable` now needs 2 runs, not 3, and item 20
  and the tied marks also change case fingerprints

### Acceptance

- AC1: met — `test_a_case_recorded_with_the_same_files_is_reusable`, `test_a_case_whose_second_arm_is_reused_plans_no_runs_for_it`, `test_a_reused_arm_keeps_its_figures_and_the_day_they_were_recorded`
- AC2: met — `test_a_change_to_a_shared_script_changes_the_fingerprint`, `test_a_case_recorded_with_the_same_files_is_reusable`, `test_a_case_recorded_with_another_model_runs_without_aido_after_all`
- AC3: met — `test_asked_to_the_round_runs_without_aido_even_when_it_could_reuse`
- AC4: met — `test_a_tied_case_runs_once_with_aido_and_keeps_its_record`, `test_a_case_is_tied_when_its_case_yaml_says_so`
- AC5: met — `test_a_full_round_runs_a_tied_case_in_full_and_records_it`
- AC6: met — `test_the_guard_with_the_application_code_before_the_entry_point_passes`, `test_the_acceptance_tests_before_the_code_fail_with_the_guard_in_the_application_code`
- AC7: met — `test_a_run_without_aido_and_no_working_bash_is_graded`, `test_a_run_without_aido_whose_environment_failed_is_invalid`
- AC8: met — `test_the_cases_that_built_a_whole_feature_get_more_than_30_turns`
- AC10: met — confirmed by the user: "What a round costs" in `docs/evals.md`, and the evals line in `AGENTS.md`
- AC11: met — the keep-lines for `/aido:2-implement` in `tests/skills.sh`: "An orchestrator skips …" and "Each child loads them in its own Step 0 …"
- AC12: met — `test_only_the_skills_that_organize_commits_or_open_or_review_a_pr_use_all_of_git_workflow`
- AC13: met — `test_the_test_driven_cycle_leaves_out_what_the_agent_does_unasked_or_other_guidelines_say`, and the keep-lines for `tdd.md` in `tests/skills.sh`
- AC16: met — confirmed by the user: the rerun with 50 turns, $8.26, recorded nothing
- AC17: met — the rerun scored higher with aido on both order checks, with no run cut off, so the build-order lines stay; `tests/skills.sh` guards them
- AC18: met — confirmed by the user: the instruction was wrong, and `/aido:2-implement` now shows the question when it can't be asked
- AC19: met — `testing-principles.md`, `code-standards.md` and `systemic-refactoring.md` are unchanged on the branch (`git diff origin/main -- <them>` prints nothing)
- AC20: met — the keep-line "A slice is **finished** only when …" for `tdd.md` in `tests/skills.sh`
- AC21: met — `test_two_runs_that_agree_are_recorded_without_a_third`, `test_a_check_that_splits_gets_a_third_run_in_that_arm`, `test_two_runs_that_differ_from_the_recorded_result_get_a_third`
- AC22: met — `test_two_agreeing_votes_decide_without_a_third`, `test_a_split_asks_a_third_vote_that_decides`
- AC23: met — `test_a_runs_cost_includes_the_judge_sessions_that_graded_it`, `test_each_vote_adds_its_cost_to_the_run`
- AC24: met — confirmed by the user: Haiku matched 126 of 129 verdicts, so the judge stays Sonnet
- AC25: met — `SmallerImplementTasks` and `HiddenHelperTrap` in `tests/test_evals.py`
