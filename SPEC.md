# Run the full eval round after aligning the skills with the best practices

> Working specification for this branch. Remove it before merging: revert the `docs: feature specification` commit.

GitHub Issue: https://github.com/joebew42/aido/#120

## Context

PR #119 reworded and restructured every skill and guideline to follow the skill-authoring best
practices. Its eval round was stopped before it recorded anything, to save usage. So nothing yet shows
that the skills still behave as well as they did in the last recorded round.

## Intent

Run the full eval round, every case, on the plugin as it is on `main` (version 6.10.0), in a sandbox,
as `docs/evals.md` describes. Commit the results the runner updates, and show whether any case scores
lower than its last recorded result.

## Out of scope

- changing any skill, guideline or eval case. A drop in score is reported, not fixed here
- a comparison with an earlier version (`--baseline`)
- bumping the plugin version, since the plugin doesn't change

## Acceptance criteria

- AC1: When the round finishes, every eval case has 3 valid runs per arm, and none is `INVALID`.
- AC2: When the round finishes, "Current results" in `docs/evals.md` and `docs/evals/latest.json` hold
  its results, recorded on plugin version 6.10.0.
- AC3 (manual): The PR lists each check whose score moved since the last recorded results, and names
  any case that scores lower.

## Plan

1. **run every eval case** (AC1, AC2) — the runner runs all cases in a sandbox and records their
   results. inside-out: follows "How to run them" in `docs/evals.md`, and `tests/evals.py` writes the
   results itself. Touches the recorded results only
   - run `python3 tests/evals.py --max-cost-usd 50` with the sandbox on
   - a case left with fewer than 3 valid runs, through `INVALID` runs or the cost limit, runs again on
     its own with `--case`
   - `tests/all.sh` stays green
2. **report what moved** (AC3) — the PR lists each check whose score moved, from the runner's
   "Changes since the last report". inside-out: follows "How to read the results" in `docs/evals.md`.
   Touches the PR description only
   - a case that scores lower is named. A drop of one run, such as `3/3` to `2/3`, is called a hint,
     with what its transcript shows

The enabling refactoring analysis was skipped.

## Progress

- [ ] 1. run every eval case
  - [x] the full round ran to its $50 limit and recorded 16 cases (the `handle-review-*` cases and
    `implement-*` up to `implement-review-records-refactorings`)
  - [x] reruns recorded `implement-loop-runs-the-relevant-tests`, `implement-writes-the-test-first`,
    `open-pr-settles-the-spec` and the six `organize-*` cases
  - [ ] rerun the seven `plan-*` cases, one `--case 'plan-*'` run, about $20
  - [ ] rerun the four `verify-*` cases, one `--case 'verify-*'` run, about $10
  - [ ] `tests/all.sh` stays green
- [ ] 2. report what moved

Paused at 90% of the usage window, to continue on another machine.

Key decisions:

- the full round costs about $90–95 at API rates, not the $40 in `docs/evals.md`, which predates many
  of the cases. The user chose to finish every case
- `implement-loop-stops-on-an-unanswered-question` is not rerun: AC1 is deferred for it. Twice, one run
  without aido came back `INVALID` ("no Bash command succeeded"). Plain Claude Code saw no aido skill
  and stopped without a working Bash command, which the runner reads as a broken environment. All 6
  runs with aido scored 1.00. A later change could score such a run low instead of `INVALID`
- for the PR report: `history_is_inside_out` in `plugins/aido/evals/organize-history-checks.sh` fails
  both arms in `organize-runs-the-tests-once`, `organize-shapes-an-inside-out-part` and
  `organize-without-a-plan`. It wants the already-completed guard after the entry point, but one commit
  per module puts the guard with `complete_task` in `lib/tasks.sh`. Replayed by hand: positions
  `1 3 4 3 5 5`, "out of order". Report it as a likely flaw in the check, not a drop in the skills
- for the PR report, to read in the transcripts: `implement-grows-an-inside-out-item-by-layer` with aido
  fell from 3/3 to 1/3; `implement-connects-the-slice-early` and `implement-finishes-the-feature`
  (`behaves-as-specified`) fell from 3/3 to 2/3, hints only. With no earlier record but low with aido:
  `implement-offers-to-organize` (0/3 on offering, recommending and naming the deferred criterion) and
  `implement-loop-runs-a-refactoring` (0/3 on `offers-organizing-without-a-second-review`)

### Acceptance

- AC1: unchecked
- AC2: unchecked
- AC3: unchecked
