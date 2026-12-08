---
description: Syncs the main plan PR with current progress from phase PRs. Invoked when the user wants to sync the main plan, update the main plan PR, update the roadmap, or runs /aido:multi-phase-sync.
disable-model-invocation: false
---

# Sync Multi-Phase Plan

**In Copilot CLI only:** before anything else, read `guidelines/copilot-cli.md` in the plugin root, two folders above this skill's base directory, and follow it. Read every guideline this skill names whole, with `view`, one file per call.

Update the main plan PR from the state of each phase PR.

Load "Commits", "Pushing Changes" and "Using GitHub CLI" in `${CLAUDE_PLUGIN_ROOT}/guidelines/git-workflow.md`.

Load `${CLAUDE_PLUGIN_ROOT}/guidelines/language.md` and follow it in everything you write for a person.

## Process

1. switch to the feature's main plan branch, and run `git fetch origin`. Never rebase it: it is
   pushed, so only add commits on top, as "Special Cases" in `git-workflow.md` says
2. check the state of every phase PR:
   - read the main plan PR's description with `gh pr view --json body`
   - take every PR number the roadmap already names, such as `(#41)`
   - fetch each one's latest state directly:
     `gh pr view <NUMBER> --json number,title,state,headRefName,mergedAt`
   - find no PR by searching, as "Using GitHub CLI" in `git-workflow.md` says
3. **the main plan PR's description** → write the roadmap's current state into a new description, in
   a file in the scratchpad. Show what changed, as "Showing What Changed" in
   `${CLAUDE_PLUGIN_ROOT}/guidelines/language.md` describes. Then `AskUserQuestion`: "Should I update
   the main plan PR's description?" — options **Update it** / **Leave it**. On **Update it**, run
   `gh pr edit <PR_NUMBER> --body-file <file>`
4. **the specification** → when the finished phases taught something it needs, show the change you
   propose. Then `AskUserQuestion`: "Should I change the specification?" — options **Change it** /
   **Leave it**. On **Change it**, edit it, commit it as `docs: update feature specification`, and
   run `git push origin <main_plan_branch>`. The permission prompt asks for the user's approval, as
   "Pushing Changes" in `git-workflow.md` describes
5. delete the local branch of each merged phase PR:
   - get its name with `gh pr view <PR_NUMBER> --json headRefName`
   - delete it with `git branch -D <branch_name>`. Skip it if it doesn't exist locally
6. when every phase is merged and the specification is fully built, `AskUserQuestion`: "Every phase
   is merged. Should I close the main plan PR?" — options **Close it** / **Leave it open**. On
   **Close it**:
   - close it with `gh pr close <PR_NUMBER> --comment "All phases completed and merged."`
   - switch to the default branch with `git switch <default-branch>`, then delete the local main plan
     branch with `git branch -D <main_plan_branch>`
7. when phases remain and step 4 proposed nothing, ask the user whether the specification needs
   changes or clarifications
8. end as "Ending a Skill" in `${CLAUDE_PLUGIN_ROOT}/guidelines/language.md` describes.

## Templates

When updating the roadmap, follow the format rules in `${CLAUDE_PLUGIN_ROOT}/guidelines/pr-roadmap.md`.
