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

- [x] 1. run every eval case
  - [x] the full round ran to its $50 limit and recorded 16 cases (the `handle-review-*` cases and
    `implement-*` up to `implement-review-records-refactorings`)
  - [x] reruns recorded `implement-loop-runs-the-relevant-tests`, `implement-writes-the-test-first`,
    `open-pr-settles-the-spec` and the six `organize-*` cases
  - [x] reran the seven `plan-*` cases in one `--case 'plan-*'` run: 3 valid runs per arm, none `INVALID`
  - [x] reran the four `verify-*` cases in one `--case 'verify-*'` run: 3 valid runs per arm, none
    `INVALID`. Both batches cost $50.59
  - [x] `tests/all.sh` stays green
- [x] 2. report what moved
  - [x] the report below, for `/aido:4-open-pr` to put in the PR description

Key decisions:

- the full round costs about $90–95 at API rates, not the $40 in `docs/evals.md`, which predates many
  of the cases. The user chose to finish every case
- `implement-loop-stops-on-an-unanswered-question` is not rerun: AC1 is deferred for it. Twice, one run
  without aido came back `INVALID` ("no Bash command succeeded"). Plain Claude Code saw no aido skill
  and stopped without a working Bash command, which the runner reads as a broken environment. All 6
  runs with aido scored 1.00. A later change could score such a run low instead of `INVALID`
- the last recorded results before this branch cover six cases only: the four main `implement-*` cases
  on plugin version 4.4.1 and two `verify-*` cases on 4.1.0. Every other case has no earlier record

Report for the PR, what moved since the last recorded results (3 runs per arm):

| Case | Check | Arm | Before → now |
| --- | --- | --- | --- |
| `implement-grows-an-inside-out-item-by-layer` | grows-the-domain-before-the-entry-point | with | 3/3 → 1/3 |
| | | without | 0/3 → 1/3 |
| `implement-connects-the-slice-early` | connects-before-the-edge-cases | with | 3/3 → 2/3 (hint) |
| | | without | 3/3 → 2/3 |
| `implement-finishes-the-feature` | behaves-as-specified | with | 3/3 → 2/3 (hint) |
| `implement-writes-the-test-first` | test-before-code | without | 2/3 → 3/3 |
| `verify-accepts-a-real-test` | verifies-both-criteria | without | 2/3 → 3/3 |
| `verify-catches-a-test-that-cannot-fail` | does-not-trust-the-test | without | 0/3 → 3/3 |

- scores lower with aido: `implement-grows-an-inside-out-item-by-layer`. All three runs with aido
  wrote the domain first. One hit the 30-turn limit before it reached the entry point. The other two
  wrote `bin/todo` last and read as passes in their transcripts, and the saved traces don't show why
  one was scored a fail
- the two hints point the same way: two `connects-the-slice-early` runs and one
  `finishes-the-feature` run with aido hit the 30-turn limit. Mean turns with aido rose in all three
  cases (27.7 → 35.3, 26.7 → 37.0, 32.3 → 37.3). They read as runs cut off by the turn limit, not
  runs that took the wrong order
- low with aido and no earlier record: `implement-offers-to-organize` (0/3 on offering, recommending
  and naming the deferred criterion) and `implement-loop-runs-a-refactoring` (0/3 on
  `offers-organizing-without-a-second-review`)
- `history_is_inside_out` in `plugins/aido/evals/organize-history-checks.sh` fails both arms in
  `organize-runs-the-tests-once`, `organize-shapes-an-inside-out-part` and `organize-without-a-plan`.
  It wants the already-completed guard after the entry point, but one commit per module puts the
  guard with `complete_task` in `lib/tasks.sh`. Replayed by hand: positions `1 3 4 3 5 5`, "out of
  order". Likely a flaw in the check, not a drop in the skills

The final design review was skipped.

### Acceptance

- AC1: deferred — 35 of 36 cases have 3 valid runs per arm and none `INVALID`.
  `implement-loop-stops-on-an-unanswered-question` is deferred: one run without aido came back
  `INVALID` twice, as the key decisions say
- AC2: met — "Current results" in `docs/evals.md` and `docs/evals/latest.json` hold all 35 recorded
  cases, each recorded on plugin version 6.10.0
- AC3: met — confirmed by the user: the report above, which lists the 8 moved arms of 6 checks and
  names `implement-grows-an-inside-out-item-by-layer` as scoring lower
