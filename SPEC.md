# The issue link in a specification opens the issue

> Working specification for this branch. Remove it before merging: revert the `docs: feature specification` commit.

GitHub Issue: https://github.com/joebew42/aido/issues/126

## Context

The issue link in a generated `SPEC.md` opens the repository's home page, not the issue. For issue
42, the link ends in `/#42` instead of `/issues/42`. The guidelines and the `/aido:deliberate` skill
give the wrong format, and the agent follows it.

## Intent

A specification written from a GitHub issue links to that issue. The link is the URL GitHub gives,
not one the agent puts together by hand.

## Out of scope

- correcting the link in specifications that already exist

## Acceptance criteria

- AC1: When a skill writes a specification for a GitHub issue, its instructions say to use the URL
  GitHub returns as the link.
- AC2: No guideline, skill or test keeps the `/#NUMBER` link format.

## Plan

The enabling refactoring analysis was skipped.

1. **Link a specification to its GitHub issue**
   - The specification template shows the line as `GitHub Issue: <issue URL>`, and says to copy the
     URL from `gh issue view <NUMBER> --json url --jq .url`.
   - That rule lives only in `specification-structure.md`. `planning-approvals.md` and the
     `/aido:deliberate` skill point to it instead of repeating a format.
   - The free checks expect the new format, and fail if the old one comes back.
   - The plugin version goes from 6.12.0 to 6.12.1.
   - The PR shows the line before and after, and says no eval case covers this change.

   *AC1, AC2 · inside-out, because it works like the other wording checks in `tests/skills.sh` · no
   code layer, only guidelines and a skill*

## Progress

- [x] 1. Link a specification to its GitHub issue
  - Gap: the checks cover what the instructions say. No eval case checks the link an agent writes.

The final design review was skipped.

### Acceptance

- AC1: met — `tests/skills.sh`: `guidelines/specification-structure.md keeps: copied from gh issue view <NUMBER> --json url --jq .url`,
  and the checks that `planning-approvals.md` and `/aido:deliberate` point to that rule
- AC2: met — `tests/skills.sh`: `no guideline, skill or test links an issue as the repository and its number`
