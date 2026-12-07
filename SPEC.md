# Align the skills with the skill-authoring best practices

> Working specification for this branch. Remove it before merging: revert the `docs: feature specification` commit.

GitHub Issue: https://github.com/joebew42/aido/#118

## Context

An audit of the skills and guidelines against Anthropic's skill-authoring best practices
(https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices) found a few bugs,
steps without exact commands, guidelines that load more than a skill needs, and text that is generic
or repeated. A skill plus its guidelines loads about 2,300 lines for `/aido:2-implement`, 2,000 for
`/aido:1-plan`, and 1,700 for `/aido:5-handle-review` and `/aido:stabilize`.

Much already follows the advice: the descriptions, the length of every `SKILL.md`, the checklists, the
examples and the evals' baseline comparison.

## Intent

Fix the bugs first. Then make each skill load less and state each rule once, without losing the
behaviour the evals measure.

## Out of scope

- running the evals on Haiku and Sonnet. The best practices ask for it, but its cost is a separate
  decision
- hitting the issue's line counts exactly. They are estimates
- any change to what a skill does beyond the fixes below

## Acceptance criteria

Bugs

- AC1: When `/aido:resolve-migration-conflict` isolates a migration from a commit with other files,
  those files are committed with the original message before the rebase continues.
- AC2: `/aido:multi-phase-sync` never rebases the main plan branch. It only adds commits on top.
- AC3: When `/aido:multi-phase-sync` changes the specification or the main plan PR description, it
  shows the change and asks first. An approved specification change is committed and pushed.
- AC4: When every phase is merged, `/aido:multi-phase-sync` asks before closing the main plan PR.
- AC5: `/aido:multi-phase-plan` and `/aido:stabilize` load every guideline their refining relies on,
  including `repository-alignment.md`, `project-conventions.md` and `code-standards.md`.
- AC6: No guideline tells agents to avoid new integration tests. Each automatable criterion gets its
  own acceptance test, as `tdd.md` says.
- AC7: The rule for how roadmap items are worded lives only in `pr-roadmap.md`, and the skills point to it.

Exact commands

- AC8: `/aido:4-open-pr` names the command that creates the draft PR, and the one that updates an
  existing PR.
- AC9: `/aido:3-organize-commits` names a way to rebuild history without an interactive rebase.
- AC10: When `/aido:3-organize-commits` has rebuilt history and the code differs from the old tip, it
  stops and shows the difference.
- AC11: Reverting the spec gives a commit named `revert: docs: feature specification`. The step names
  the command, and `git-workflow.md` allows the `revert` prefix.
- AC12: When `/aido:stabilize` carries over a PR from a fork, or one with binary files, the changes
  arrive whole.
- AC13: Every subagent `/aido:map-architecture` starts gets the Shared Brief and every guideline section
  its brief relies on.
- AC14: `/aido:multi-phase-plan` shows the main plan PR's title and description, and asks before
  creating it. Its checklist includes "Writing a GitHub Body".
- AC15: A saved refactoring idea has a Category field, and `/aido:assess-architecture` fills it.
- AC16: When a step's command can't run in the environment, such as an interactive rebase, the skill
  asks the user to run it.

Load less

- AC17: `specification.md` is split into three guidelines: finding and reading the spec file, the spec
  structure, and closing the spec. Each skill loads only those it uses.
- AC18: `language.md` loses its plan, design-notes and finding examples. "One Item at a Time" is stated
  once, and loaded only by the skills that ask one item at a time.
- AC19: Every guideline longer than 100 lines opens with a table of contents.
- AC20: When a section a skill uses relies on another guideline, the skill loads that guideline too.

Say each rule once

- AC21 (manual): The advice a strong model already knows is gone: magic numbers, SOLID, parameter
  order, flaky tests, migration "Common Issues" and "When to Use This Skill", and the rest the issue lists.
- AC22: `/aido:2-implement` points to `tdd.md` for step size, the outside-in first slice, the goal-post
  test and running tests after each change.
- AC23 (manual): `/aido:2-implement`'s Red Flags list only failure modes agents hit, not its own body again.
- AC24: Thin infrastructure is explained in one guideline, and the others point to it.
- AC25: `/aido:4-open-pr` states its PR description rules once.
- AC26: `/aido:5-handle-review` points to `evolving-guidelines.md` instead of restating it.
- AC27: `/aido:stabilize` shows only the lines it adds to the spec structure, not the whole template.
- AC28: `/aido:1-plan` states the checks before moving the draft to `SPEC.md` once.

Consistent words

- AC29: Skills and guidelines call the PR that tracks phases the "main plan PR".
- AC30: The step size that writes all of a unit's tests before its code is called "all tests together".
- AC31: A plan item carries a mode. A unit is code the item grows. A slice is one step of an outside-in
  item. "part" isn't used for any of these.
- AC32: `/aido:assess-architecture` says "finding", not "candidate", in Steps 3 to 5.
- AC33: `git-workflow.md` names the default branch `<default-branch>`, and rebases onto
  `origin/<default-branch>`.
- AC34: A reference to a section heading is quoted. Bold marks only a reference to a bold label.

Checks

- AC35 (manual): The matching eval cases score no lower than the last full round.
- AC36: `tests/all.sh` passes.

## Plan

1. **refactor: check that every named guideline exists** (enabling) — the free checks fail when a
   skill or guideline names a guideline file that isn't there, with or without a section. Touches
   infrastructure
   - a file name given only as an example, such as `shared-todo-lists.md`, is not matched
2. **refactor: let the parts of `specification.md` stand alone** (enabling) — the spec-file part stops
   pointing into the closing part, and states the two facts it needs in place. Touches domain
   - closing may still point at the spec file: every skill that closes a spec also resolves it
3. **refactor: drop pointers that are only mentions** (enabling) — a guideline names another only where
   it can't be followed without it. Touches domain
   - the candidates are in `language.md`, `git-workflow.md`, `project-conventions.md`,
     `code-standards.md` and `architecture-index.md`. You confirm each one before it goes
   - "Comments" in `code-standards.md`, used before every commit, stays a load
4. **refactor: share `/aido:1-plan`'s approval and hand-off steps** (enabling) — where a draft comes
   from, approving a draft, approving a plan and choosing how to continue move into one guideline.
   `/aido:1-plan`, `/aido:multi-phase-plan` and `/aido:stabilize` load it. Touches domain
   - the questions keep their wording, so the eval cases still measure them
5. **commit the rest of an isolated migration's commit** (AC1, AC16) — the other files go into a
   commit with the original message before the rebase continues. inside-out: follows Step 2 of
   `/aido:resolve-migration-conflict`, including its fallback when an interactive rebase can't run.
   Touches domain
6. **sync the main plan without rewriting it** (AC2, AC3, AC4) — the sync stops rebasing, shows each
   change and asks before writing it, and asks before closing the main plan PR. inside-out: follows
   "Pushing Changes" and "Special Cases" in `git-workflow.md`. Touches domain
7. **load what refining relies on** (AC5) — `/aido:multi-phase-plan` and `/aido:stabilize` load
   `repository-alignment.md`, `project-conventions.md` and `code-standards.md`. inside-out: follows
   the loads in `/aido:1-plan`. Touches domain
8. **one rule for integration tests** (AC6) — `code-standards.md` drops "rather than adding new ones",
   keeps "don't repeat unit-level assertions", and points to `tdd.md`. inside-out: follows "The Modes"
   in `tdd.md`. Touches domain
9. **one rule for roadmap wording** (AC7) — `/aido:multi-phase-plan` and `/aido:4-open-pr` point to
   `pr-roadmap.md` instead of stating their own rule. inside-out: follows "Writing Good Roadmap
   Descriptions" in `pr-roadmap.md`. Touches domain
10. **create and update the PR with named commands** (AC8) — `/aido:4-open-pr` creates a draft PR with
    `gh pr create --draft`, and updates an existing one with `gh pr edit`. inside-out: follows "Using
    GitHub CLI" in `git-workflow.md`. Touches domain
11. **rebuild history without an interactive rebase** (AC9, AC10, AC16) — `/aido:3-organize-commits`
    rebuilds unpushed history with `git reset` and fresh commits, then stops if `git diff <old-tip>
    HEAD` shows anything. inside-out: follows the fallback in Step 2 of
    `/aido:resolve-migration-conflict`. Touches domain
12. **name the revert command for the spec** (AC11) — the outcome commit is made with
    `git revert --no-commit` and an explicit subject, and `git-workflow.md` allows `revert`.
    inside-out: follows the settled check in "When the Spec Is Settled". Touches domain
13. **carry over PRs from forks and binary files** (AC12) — `/aido:stabilize` takes the PR's changes in a
    way that works for forks and keeps binary files. in-unit: which command does both is unsettled.
    `gh pr diff` may drop binary files, and fetching `pull/<n>/head` with `git diff --binary` is the
    candidate. Touches domain
14. **brief the map's subagents fully** (AC13) — every `/aido:map-architecture` brief gets the Shared
    Brief, and the catalogue briefs get "Architecture" and "Comments" from `code-standards.md`.
    inside-out: follows "The Shared Brief" in `subagents.md`. Touches domain
15. **preview the main plan PR** (AC14) — `/aido:multi-phase-plan` shows the title and description and
    asks before creating it, and its checklist names "Writing a GitHub Body". inside-out: follows the
    approval before posting in `git-workflow.md`. Touches domain
16. **give saved ideas a Category** (AC15) — the saved-idea format gets a Category field, which
    `/aido:assess-architecture` fills. inside-out: follows "Parking an opportunity" in
    `systemic-refactoring.md`. Touches domain
17. **split `specification.md` in three** (AC17) — the spec file, the spec structure and closing the
    spec become three guidelines, and each skill loads only those it uses. inside-out: follows the
    parts item 2 makes stand alone. Touches domain, infrastructure
    - the pinned phrases and single-owner checks move to the new files
18. **trim `language.md`** (AC18) — the plan, design-notes and finding examples go. "One Item at a
    Time" and "Asking about a finding" move into one small guideline, loaded only by the skills that ask
    one item at a time. inside-out: the examples already exist in the spec structure and
    `systemic-refactoring.md`. Touches domain
19. **cut what a strong model already knows** (AC21) — the generic advice the issue lists goes.
    inside-out: the issue names each passage. Touches domain
20. **let `/aido:2-implement` point to `tdd.md`** (AC22, AC23) — step size, the outside-in first slice,
    the goal-post test and running tests after each change are pointers. Red Flags keep only the
    failure modes agents hit. inside-out: follows "The Modes" and "Step Size" in `tdd.md`. Touches domain
21. **give each repeated rule one owner** (AC24, AC25, AC26, AC27, AC28) — thin infrastructure, the PR
    description rules, evolving guidelines, the spec template in `/aido:stabilize` and `/aido:1-plan`'s
    approval checklist are each stated once. inside-out: follows "1. Infrastructure" in
    `code-standards.md` and `evolving-guidelines.md`. Touches domain
22. **use one word for each thing** (AC29, AC30, AC31, AC32, AC33, AC34) — main plan PR, "all tests
    together", item, unit and slice, "finding", `<default-branch>`, and quoted heading references.
    inside-out: follows the decisions in the acceptance criteria. Touches domain
    - the README says "main plan PR" too
23. **load one level deep** (AC20) — each skill loads every guideline that the sections it uses rely
    on. inside-out: follows "Reading Guidelines" in `copilot-cli.md`. Touches domain
24. **add tables of contents** (AC19) — every guideline still over 100 lines opens with one, and a free
    check fails when one is missing. inside-out: follows the checks in `tests/skills.sh`. Touches domain,
    infrastructure
25. **release and measure** (AC35, AC36) — the plugin version goes to 6.10.0, and `tests/all.sh`
    passes. inside-out: follows "Conventions for changes" in `AGENTS.md`. Touches infrastructure
    - one paid run of the matching eval cases is asked about first
    - the multi-phase sync questions have no eval case, which the PR says

## Design notes

- **Where it belongs:** each rule already has a natural owner, and this work moves text to it. Only
  asking one item at a time needs a new home.
  - the spec file is used by every spec skill, the structure by those that write or read sections,
    and closing only by `/aido:3-organize-commits`, `/aido:4-open-pr` and `/aido:5-handle-review`
  - thin infrastructure belongs to `code-standards.md` — "1. Infrastructure"
  - roadmap wording belongs to `pr-roadmap.md` — "Writing Good Roadmap Descriptions"
- **Existing behaviour and abstractions to reuse:** the free checks catch most mistakes a move can make.
  - a reference to a section that no longer exists fails by name. Item 1 adds the same for plain file names.
    `tests/skills.sh` — `section_exists`
  - a pinned phrase that moves fails by name, which guides each move. `tests/skills.sh` — the phrase table
  - a guideline cited for one rule counts as loaded. `copilot-cli.md` — "Reading Guidelines"
- **Boundaries that must hold:** four repository conventions limit the moves.
  - guidelines refer to each other by file name, and never point into a skill
  - every skill keeps the language load line, the Copilot line and `"Ending a Skill" in language.md`, so
    "Ending a Skill" and "Showing What Changed" stay in `language.md`
  - the marker line stays word for word in the template and in the leftover check, now in two guidelines
  - the question wording item 4 moves stays word for word, as the eval cases measure it
- **Other modules or consumers affected:** the moves reach the checks, other guidelines and every
  subagent brief.
  - `git-workflow.md`, `tdd.md`, `project-conventions.md`, `refining-a-draft.md` and
    `repository-alignment.md` cite sections of `specification.md`
  - `subagents.md` copies `language.md` into every brief, so trimming it shortens them all
  - the bold references to headings are pinned in `tests/skills.sh`, and change with AC34
- **Enabling refactorings (planned):** items 1 to 4: the file check, the standalone parts of
  `specification.md`, dropping mere mentions, and the shared approval steps.
- **Deferred:** none
- **Open questions:** none

## Progress

- [x] 1. refactor: check that every named guideline exists
  - `tests/skills.sh` fails when a skill or guideline names a guideline or skill file that isn't there
  - a bare lowercase `name.md` counts as a guideline. A path with another folder, such as
    `docs/specs/shared-todo-lists.md`, is not matched
  - committed as `test:`, since it touches only test files
- [x] 2. refactor: let the parts of `specification.md` stand alone
  - the spec-file part now says in place that a spec outside the root belongs to the repository, and
    that a revert commit removes the spec once the commits are organized
- [x] 3. refactor: drop pointers that are only mentions
  - eleven pointers went, in `git-workflow.md`, `project-conventions.md`, `code-standards.md`,
    `language.md` and `architecture-index.md`, as the user confirmed
  - kept as loads: "Comments" before every commit, "Writing a GitHub Body" for replies, and the
    roles line in `architecture-index.md`
- [x] 4. refactor: share `/aido:1-plan`'s approval and hand-off steps
  - new guideline `planning-approvals.md`: where the draft comes from, approving the draft, approving
    the plan, choosing how to continue, and the hand-off
  - `/aido:1-plan`, `/aido:multi-phase-plan` and `/aido:stabilize` load it. No guideline or skill
    points into `/aido:1-plan` any more
  - the questions keep their wording. Their pins moved to the new guideline
  - `/aido:1-plan`'s route question stays in the skill: only it judges a small change
- [x] 5. commit the rest of an isolated migration's commit
  - Step 2 commits what is left of the original commit with its message, and checks the tree is
    clean before `git rebase --continue`
  - when the interactive rebase can't run, the user is asked to run it and say when it paused
  - the fallback points to a new "Rebuilding Without an Interactive Rebase" in `git-workflow.md`,
    which item 11 reuses. It already holds the `git diff <old-tip> HEAD` stop (AC10)
  - each behaviour is pinned in `tests/skills.sh`. No eval case covers this skill
- [x] 6. sync the main plan without rewriting it
  - the sync fetches and never rebases. A free check fails if the skill names `git rebase`
  - the main plan PR's new description is shown and asked about, then set with
    `gh pr edit --body-file`
  - a specification change is shown and asked about, then committed as
    `docs: update feature specification` and pushed
  - closing the main plan PR is asked first. It switches to the default branch before deleting the
    main plan branch
  - no eval case covers this skill, which the PR will say
- [x] 7. load what refining relies on
  - `/aido:multi-phase-plan` and `/aido:stabilize` load `refining-a-draft.md`,
    `repository-alignment.md`, `project-conventions.md` and `code-standards.md`
  - `/aido:1-plan` lacked `project-conventions.md` too, so it gets the same load line
  - a free check fails when a skill that refines a draft doesn't name all three
- [x] 8. one rule for integration tests
  - `code-standards.md` no longer says to update existing integration tests rather than add new
    ones. It keeps "don't repeat unit-level assertions" and points to "The Modes" in `tdd.md`
  - a free check fails if any guideline says "rather than adding new" again
- [x] 9. one rule for roadmap wording
  - `pr-roadmap.md` gained the one rule only `/aido:multi-phase-plan` had: leave out how it is
    built. Its example became a "Common Mistakes" line
  - `/aido:multi-phase-plan` and `/aido:4-open-pr` point to it
  - a free check fails when a skill words roadmap items itself
- [x] 10. create and update the PR with named commands
  - a new "Open or update it" step after the review: `gh pr view` finds the branch's PR, then
    `gh pr create --draft --body-file`, or `gh pr edit --body-file` and `gh pr ready` for an
    existing one
- [x] 11. rebuild history without an interactive rebase
  - a new Step 3 rebuilds the unpushed commits as "Rebuilding Without an Interactive Rebase" in
    `git-workflow.md` describes, from the merge base, and never runs `git rebase -i`
  - when `git diff <old-tip> HEAD` shows anything, it stops and shows the difference before any test
  - when it can't rebuild that way, the user is asked to run the interactive rebase
- [x] 12. name the revert command for the spec
  - the outcome commit is `git revert --no-commit <spec-sha>`, then a commit with the explicit
    subject, so git's own `Revert "..."` subject never lands
  - `git-workflow.md` lists `revert` among the prefixes
- [x] 13. carry over PRs from forks and binary files
  - a PR is carried over with `git fetch origin pull/<number>/head`, then
    `git diff --binary origin/<default-branch>...FETCH_HEAD | git apply`. A remote branch gets
    `--binary` too
  - tried in a scratch repository: the PR ref needs no branch on origin, and without `--binary`
    `git apply` refuses the binary file
- [x] 14. brief the map's subagents fully
  - the area discovery and the catalogue briefs get "The Shared Brief". The catalogue's exception is
    writing its own area's files
  - the catalogue briefs also get "Architecture" and "Comments" from `code-standards.md`
  - the update mode reuses both briefs, so it is covered too
- [x] 15. preview the main plan PR
  - a new "Preview and Create It" shows the title and whole description and asks first, then runs
    `gh pr create --draft --body-file`
  - the checklist names "Writing a GitHub Body" in `github-issues.md`
- [x] 16. give saved ideas a Category
  - the saved-idea format in "Parking an opportunity" opens with **Category**, one of the four design
    smells. `/aido:assess-architecture` fills it from its finding
- [x] 17. split `specification.md` in three
  - `specification-file.md`, `specification-structure.md` and `closing-the-specification.md`
    replace it. Every section reference points to the file that holds the section
  - each skill loads only the parts it uses: closing only in `/aido:3-organize-commits`,
    `/aido:4-open-pr` and `/aido:5-handle-review`
  - the pins and single-owner checks moved with their text. `specification-file.md` may also name
    the revert commit, since it reads a closed spec
- [x] 18. trim `language.md`
  - new guideline `asking-one-at-a-time.md` holds "One Item at a Time" and **Asking about a
    finding**. Only `/aido:1-plan`, `/aido:2-implement` and `/aido:5-handle-review` load it
  - `language.md` lost its plan, design-notes and finding examples. The spec structure and
    `systemic-refactoring.md` already show them
  - free checks fail when the examples come back, when another file says how to ask one item at a
    time, or when another skill loads the new guideline
- [x] 19. cut what a strong model already knows
  - cut from `code-standards.md`: magic numbers, SOLID, keeping concerns separate, wrapping style,
    parameter order and parameter objects. Single Level of Abstraction and third-party contracts stay
  - `tdd.md`'s REFACTOR step looks for duplication and mixed levels of abstraction, without the list
  - `testing-principles.md` keeps the precise-assertion rule and its example, without the generic
    bullets
  - `/aido:resolve-migration-conflict` lost "When to Use This Skill" and "Common Issues"
  - `systemic-refactoring.md` lost "Before recording a finding". Its pin went too
  - a free check fails when any of these phrases comes back
- [x] 20. let `/aido:2-implement` point to `tdd.md`
  - the outside-in first slice, the goal post and the small refactoring steps point to `tdd.md`
  - `tdd.md`'s goal post now says to confirm it fails for the right reason, and that it isn't one of
    the inner loop's failing tests. That moved from the skill
  - Red Flags dropped six lines that only repeated a rule the body states once: the per-commit gate,
    unrelated cleanup, the broad scan, skipping the final design review, changing a criterion
    without agreement, and building past a conflict with the repository
  - a free check fails when the skill restates these `tdd.md` rules
- [x] 21. give each repeated rule one owner
  - `testing-principles.md` points to "1. Infrastructure" in `code-standards.md` for thin
    infrastructure, and lost its API endpoint example, which repeated the bullets above it
  - `/aido:4-open-pr`'s checklist points to **Default Sections** and **Optional Sections** instead
    of repeating them
  - `/aido:5-handle-review` keeps one paragraph pointing to `evolving-guidelines.md`. Its "Worth
    examining" list moved into step 1 there
  - `/aido:stabilize` shows only its own lines and sections. The marker check now covers only the
    template in `specification-structure.md`
  - `/aido:1-plan` has one "Before Moving the Draft" checklist, which both routes use
  - a free check fails when any of these rules is stated twice again
- [x] 22. use one word for each thing
  - the multi-phase skill, its description and the README call it the main plan PR
  - `tdd.md` calls the step size "all tests together". The README's "test-first" stays: it means
    test-driven, not the step size
  - `tdd.md`, `git-workflow.md`, `/aido:2-implement`, `/aido:3-organize-commits` and the README say
    item, unit or slice where they said part. A phase's part stays, since a phase carries no mode
  - `/aido:assess-architecture` says finding in Steps 3 to 5
  - `git-workflow.md` rebases with `git rebase origin/<default-branch>`. `/aido:1-plan`'s Step 0
    and the migration skill's opening say the default branch too
  - the free checks now fail when a bold reference names a heading. Nine references to headings
    became quoted
  - a free check covers each of these words
- [x] 23. load one level deep
  - a free check fails when a skill uses a guideline section that names a guideline the skill
    doesn't name. It reads each section's own text, up to the next heading or bold label
  - `/aido:3-organize-commits` and `/aido:resolve-migration-conflict` now load "Comments" in
    `code-standards.md`, which "Before Every Commit" relies on
  - showing findings moved from "Approve the Plan" into `/aido:1-plan`, the only skill whose plan
    has findings, so `/aido:stabilize` doesn't need `systemic-refactoring.md`
- [x] 24. add tables of contents
  - nine guidelines open with a `## Contents` list of their sections
  - `specification-structure.md` kept the `###` level from the split. Its sections are now `##`, and
    the template got its own "The Template" section, so the contents come first
  - `systemic-refactoring.md` has only bold labels, which skills cite and AC34 keeps bold. Its
    contents list those labels
  - a free check fails when a guideline over 100 lines doesn't open with its contents, or leaves out
    a `##` section. Headings inside code blocks don't count
- [x] 25. release and measure
  - the plugin version is 6.10.0, and `tests/all.sh` passes
  - the full eval round was started, then stopped after 10 of 37 cases and $31, to save the user's
    usage. It records only when it finishes, so nothing was recorded. The full round costs about
    $115 now, not the $40 `docs/evals.md` says
  - the multi-phase sync questions have no eval case, which the PR should say

The final design review was skipped.

### Acceptance

- AC1: met — pinned in `tests/skills.sh`: the rest of the commit is committed with its message before `git rebase --continue`
- AC2: met — `multi-phase-sync never rebases the main plan branch` in `tests/skills.sh`
- AC3: met — pins on the description and specification questions, and the commit and push
- AC4: met — pin on "Every phase is merged. Should I close the main plan PR?"
- AC5: met — `<skill> refines a draft and loads <guideline>` checks in `tests/skills.sh`
- AC6: met — `no guideline tells agents to avoid new integration tests`, and the `code-standards.md` pin
- AC7: met — `only pr-roadmap.md says how roadmap items are worded`
- AC8: met — pins on `gh pr create --draft` and `gh pr edit` in `/aido:4-open-pr`
- AC9: met — pin on the rebuild step in `/aido:3-organize-commits`
- AC10: met — pin on the `git diff <old-tip> HEAD` stop
- AC11: met — pins on `git revert --no-commit` and the `revert` prefix
- AC12: met — pins on the PR-ref and `--binary` commands, tried in a scratch repository
- AC13: met — pins on both map briefs
- AC14: met — pins on the main plan PR preview and "Writing a GitHub Body"
- AC15: met — pins on the Category field and its filling
- AC16: met — pins on asking the user to run the interactive rebase, in `/aido:resolve-migration-conflict` and `/aido:3-organize-commits`
- AC17: met — the three files exist, the old one is gone, and `tests/skills.sh` passes on every reference
- AC18: met — `language.md leaves plan, design-notes and finding examples…`, `only asking-one-at-a-time.md says how to ask one item at a time` and `only the skills that ask one item at a time load asking-one-at-a-time.md` in `tests/skills.sh`
- AC19: met — `guidelines/<name> opens with its contents` and `lists <section> in its contents` in `tests/skills.sh`, with `test_a_long_guideline_without_contents_fails`, `test_contents_missing_a_section_fails` and `test_a_heading_inside_a_code_block_is_not_a_section`
- AC20: met — `test_every_skill_names_the_guidelines_its_sections_rely_on` in `tests/test_skills.py`
- AC21: met — confirmed by the user: the list of passages cut in item 19, guarded by `skills and guidelines leave out advice a strong model already knows`
- AC22: met — `2-implement points to tdd.md instead of restating it`, and the pins on its pointers to "The Modes", "`outside-in`" and **REFACTOR**
- AC23: met — confirmed by the user: the ten Red Flags kept and the six dropped
- AC24: met — `only code-standards.md explains thin infrastructure`
- AC25: met — `4-open-pr states its PR description rules once`
- AC26: met — `5-handle-review points to evolving-guidelines.md instead of restating it`
- AC27: met — `stabilize shows only what it adds to the spec structure`
- AC28: met — `1-plan states the checks before moving the draft once`
- AC29: met — `the PR that tracks phases is called the main plan PR`
- AC30: met — `the step size that writes a unit's tests together is called all tests together`
- AC31: met — `item, unit and slice name what carries a mode, not part`
- AC32: met — `assess-architecture says finding, not candidate, in Steps 3 to 5`
- AC33: met — `git-workflow.md rebases onto origin/<default-branch>`
- AC34: met — every bold reference is checked as a bold label in `tests/skills.sh`, with `test_a_bold_reference_to_a_heading_fails`
- AC35: deferred — the full eval round was stopped before it recorded anything, to save usage. Run it later in a sandbox, or with `--case` for the six cases that have earlier results
- AC36: met — `tests/all.sh` passed after the version bump
