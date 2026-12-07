---
description: Takes over work done outside this workflow — an existing PR, a remote branch, or local changes — and sets up a fresh branch and feature spec to bring it in line with the guidelines, or a draft spec to rebuild it in phases. Invoked when the user wants to stabilize, take over, adopt or rework someone else's PR or branch, or runs /aido:stabilize.
disable-model-invocation: false
---

# Stabilize Existing Work

**In Copilot CLI only:** before anything else, read `guidelines/copilot-cli.md` in the plugin root, two folders above this skill's base directory, and follow it. Read every guideline this skill names whole, with `view`, one file per call.

Take over a change started outside this workflow. Set it up so `/aido:2-implement`,
`/aido:3-organize-commits` and `/aido:4-open-pr` can carry it to a clean PR, or so
`/aido:multi-phase-plan` can split it into phases.

Resolve `SPEC.md` and `SPEC.draft.md` first, as "The Specification File" in
`${CLAUDE_PLUGIN_ROOT}/guidelines/specification-file.md` describes.

This skill **reads** the original work and **prepares** a new branch and `SPEC.md`, or, in phases,
only `SPEC.draft.md`. It builds nothing. It never pushes to, rewrites, comments on or closes the original PR or branch.

Load `${CLAUDE_PLUGIN_ROOT}/guidelines/language.md` and follow it in everything you write for a person.

## Step 0: Load Context

- run `git fetch origin`
- load `${CLAUDE_PLUGIN_ROOT}/guidelines/code-standards.md`,
  `${CLAUDE_PLUGIN_ROOT}/guidelines/git-workflow.md`,
  `${CLAUDE_PLUGIN_ROOT}/guidelines/testing-principles.md`, `${CLAUDE_PLUGIN_ROOT}/guidelines/tdd.md`,
  `${CLAUDE_PLUGIN_ROOT}/guidelines/project-conventions.md`,
  `${CLAUDE_PLUGIN_ROOT}/guidelines/planning-approvals.md`,
  `${CLAUDE_PLUGIN_ROOT}/guidelines/refining-a-draft.md`,
  `${CLAUDE_PLUGIN_ROOT}/guidelines/repository-alignment.md`,
  `${CLAUDE_PLUGIN_ROOT}/guidelines/specification-file.md` and
  `${CLAUDE_PLUGIN_ROOT}/guidelines/specification-structure.md`
- gather the host repository's conventions as
  `${CLAUDE_PLUGIN_ROOT}/guidelines/project-conventions.md` describes
- on a leftover spec, stop, as "A Leftover Spec" in
  `${CLAUDE_PLUGIN_ROOT}/guidelines/specification-file.md` describes
- if `SPEC.md` or `SPEC.draft.md` already exists in the working directory, stop and tell the user:
  this skill creates a new one

## Step 1: Identify the Original Work

Ask with `AskUserQuestion`:

- Question: "Which work should I take over?"
- Options:
  - **A pull request** — then ask for the PR number or URL
  - **A remote branch** — then ask for the branch name
  - **My local changes** — the uncommitted and unpushed changes in this working directory

Gather the change:

- **pull request**:
  ```
  gh pr view <number> --json number,url,title,body,headRefName,baseRefName,commits,files
  gh pr diff <number>
  ```
- **remote branch**:
  ```
  git log --oneline origin/<default-branch>..origin/<branch>
  git diff origin/<default-branch>...origin/<branch>
  ```
- **local changes**: `git status`, `git diff`, `git diff --staged`, and any commits not yet on the
  default branch (`git log --oneline origin/<default-branch>..HEAD`)

Read the touched files in full where the diff alone doesn't show how the change fits in.

**Keeping local changes aside.** Whenever a later step keeps local changes aside, run
`git stash push -u -m "stabilize: original work"`. The stash holds them, untracked files included,
and leaves the working directory clean.

## Step 2: Understand the Change

Show the user, briefly:

1. **Type** — feature, fix, refactor or chore
2. **Intent** — what the change is for, in plain words, from the user's or product's point of view.
   Use the PR description and commit messages, but trust the code where they disagree
3. **Gaps against the guidelines** — only concrete ones you checked, each with its file:
   - layers and the Dependency Rule: logic in infrastructure, inner code naming anything in
     infrastructure, behaviour that belongs on an aggregate (see "Architecture" in
     `code-standards.md`)
   - tests: behaviour not covered, the wrong test level, mocked internals
   - commit shape: mixed concerns, vague or non-semantic messages, history out of order
   - anything else in the loaded guidelines that the change breaks

If the change has no real gaps, say so. Stabilizing may then only mean fixing the commit history, and
the user should know that before choosing a strategy.

## Step 2.5: Choose One Change or Phases

Ask with `AskUserQuestion`:

- Question: "Should I plan this work as one change, or in phases?"
- Options:
  - **One change** — one branch, one `SPEC.md` and one PR, rebuilt or carried over
  - **In phases** — `/aido:multi-phase-plan` splits the work into phases, and each phase rebuilds
    its part in its own PR. The main spec names the original work, as a reference while planning the
    phases

Recommend **In phases** when the work spans several areas, or would make one large PR. Recommend
**One change** otherwise. Files with different jobs are different areas: in a TODO app, the task
rules, the storage and the screen that shows a task are three. Say in the recommended option why.

- **One change** → go on at Step 3
- **In phases** → go on at "The Phases Route" below

## Step 3: Propose a New Branch

Ask with `AskUserQuestion`:

- Question: "How should I bring this work onto a new branch?"
- Options:
  - **Reimplement from scratch** — a new branch from the default branch. The original stays untouched
    as a reference, and every behaviour is grown again with TDD
  - **Carry over and adjust** — a new branch from the default branch, with the original changes
    applied as uncommitted work. `/aido:2-implement` then adjusts them and commits in small steps
  - **Cancel** — stop here

Recommend the option the gaps point to: many layer or test gaps → reimplement. Mostly sound code
with a messy history → carry over.

## Step 4: Create the Branch

1. ask for a GitHub Issue ID, if there is one. If the original PR title, description or branch name
   already names an issue, offer it as the default
2. name the branch as **Branch Naming** in `git-workflow.md` describes. It must differ from the
   original branch's name
3. create it as **Creating a Branch** in `git-workflow.md` describes:
   - **reimplement**:
     - local changes → first keep them aside, as **Keeping local changes aside** in Step 1 says, then
       create the branch
     - PR or remote branch → create the branch
   - **carry over**:
     - local changes → first keep them aside, as **Keeping local changes aside** in Step 1 says, then
       create the branch, then `git stash apply`. Keep the stash as a backup
     - PR → create the branch, then
       `git fetch origin pull/<number>/head && git diff --binary origin/<default-branch>...FETCH_HEAD | git apply`.
       The PR's ref works when its branch lives in a fork, and `--binary` keeps binary files whole
     - remote branch → create the branch, then
       `git diff --binary origin/<default-branch>...origin/<original-branch> | git apply`
   - if `git apply` or `git stash apply` hits conflicts, stop and show them to the user. Don't
     resolve them silently

## Step 5: Write and Approve the Specification

Write the first version into `SPEC.draft.md`, which is never committed. It follows "The
Specification Structure" in `${CLAUDE_PLUGIN_ROOT}/guidelines/specification-structure.md`, with this skill's
own lines and sections added:

```markdown
# <descriptive title>

> Working specification for this branch. Remove it before merging: revert the `docs: feature specification` commit.

GitHub Issue: <repo link>/#<NUMBER>   (or omit)
Original work: <PR #N (url) | branch origin/<name> | local changes: stash "stabilize: original work", and any commits on <branch> not on the default branch>
Strategy: <reimplement from scratch | carry over and adjust | rebuild in phases>

## What the original does
<short summary of the behaviour it introduces, per layer>

## Gaps against the guidelines
<from Step 2>

## Context
<why the change is needed>

## Intent
<from Step 2 — what the change must achieve, not how>

## Out of scope
<what it deliberately does not do>

## Acceptance criteria
- AC1: <one checkable statement — the behaviour the original work was meant to deliver>

## Plan
<the changes, written and ordered as "Plan Items" in "The Specification Structure" describes, each
feature item naming its mode and reason as "The Modes" in `tdd.md` defines them. A carry-over item is
normally inside-out, citing the original work>
```

- refine it with the user as `${CLAUDE_PLUGIN_ROOT}/guidelines/refining-a-draft.md` describes,
  alignment check included. Don't ask about the enabling refactoring analysis
- propose the plan and **wait for explicit approval**, as "Approve the Plan" in `planning-approvals.md`
  describes. Leave its question on how to continue to Step 6 below. Update the draft with any changes the
  user asks for
- once approved, move it with `mv SPEC.draft.md SPEC.md`. Then follow "The Specification File" in
  `${CLAUDE_PLUGIN_ROOT}/guidelines/specification-file.md` for the draft
- commit **only** `SPEC.md`, with the exact message `docs: feature specification`. In carry-over mode
  the original changes stay uncommitted, for `/aido:2-implement` to commit step by step

## Step 6: Hand Off

Tell the user the branch is ready. Then ask the question in "Choose How to Continue" in
`${CLAUDE_PLUGIN_ROOT}/guidelines/planning-approvals.md` with `AskUserQuestion`, and go on as its
"Hand Off" describes. Ask nothing else about the hand-off.

In carry-over mode, leave out **Implement in a worktree**, and keep **Implement in a fresh context**.
The uncommitted original changes live in this working directory, and only the fresh context stays in
it. `/aido:2-implement` then adjusts and commits those changes instead of writing them again.

## The Phases Route

The user chose **In phases** in Step 2.5. Each phase rebuilds its part from the default branch, so
nothing is carried over. The main spec names the original work, as a reference while planning the
phases. Don't ask Step 3's question, and create no branch.

1. **local changes** → keep local changes aside, as **Keeping local changes aside** in Step 1 says.
   The working directory is left clean
2. write `SPEC.draft.md` from Step 5's template, with `Strategy: rebuild in phases`, and no `## Plan`.
   Don't refine it, and commit nothing. `/aido:multi-phase-plan` approves and refines it, splits the
   work into phases, and keeps the lines and sections about the original work
3. ask with `AskUserQuestion`: "The draft specification is ready. Should I start
   `/aido:multi-phase-plan` now?" — options **Plan the phases now** / **Stop here**. Go on as
   **Hand-off Outcomes** in `git-workflow.md` describes. On **Stop here**, tell the user to run
   `/aido:multi-phase-plan` later, not `/aido:1-plan`, which would plan the draft as one change

## STOP — Skill Complete

**Do NOT implement anything, organize commits, or open a PR in this skill.** Only
`/aido:2-implement` builds, and it offers the steps after it.

Whenever this skill ends, also when it stops early, end as "Ending a Skill" in
`${CLAUDE_PLUGIN_ROOT}/guidelines/language.md` describes.
