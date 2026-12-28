#!/usr/bin/env bash

root="$(cd "$(dirname "$0")/.." && pwd)"
failures=0

language_rule='Load `${CLAUDE_PLUGIN_ROOT}/guidelines/language.md` and follow it in everything you write for a person.'

for skill in "$root"/plugins/aido/skills/*/SKILL.md; do
  name="$(basename "$(dirname "$skill")")"

  if grep -qxF "$language_rule" "$skill"; then
    echo "ok   - $name loads the language rule"
  else
    echo "FAIL - $name loads the language rule"
    failures=$((failures + 1))
  fi
done

copilot_rule='**In Copilot CLI only:** before anything else, read `guidelines/copilot-cli.md` in the plugin root, two folders above this skill'"'"'s base directory, and follow it. Read every guideline this skill names whole, with `view`, one file per call.'

if [ -f "$root/plugins/aido/guidelines/copilot-cli.md" ]; then
  echo "ok   - the Copilot CLI guideline exists"
else
  echo "FAIL - the Copilot CLI guideline exists"
  failures=$((failures + 1))
fi

for skill in "$root"/plugins/aido/skills/*/SKILL.md; do
  name="$(basename "$(dirname "$skill")")"

  if [ "$(awk 'started && NF { print; exit } /^# / { started = 1 }' "$skill")" = "$copilot_rule" ]; then
    echo "ok   - $name loads the Copilot CLI guideline first"
  else
    echo "FAIL - $name loads the Copilot CLI guideline first"
    failures=$((failures + 1))
  fi
done

ending_rule='"Ending a Skill" in `${CLAUDE_PLUGIN_ROOT}/guidelines/language.md`'

for skill in "$root"/plugins/aido/skills/*/SKILL.md; do
  name="$(basename "$(dirname "$skill")")"

  if tr -s ' \n' ' ' < "$skill" | grep -qF "$ending_rule"; then
    echo "ok   - $name ends with the ending block"
  else
    echo "FAIL - $name ends with the ending block"
    failures=$((failures + 1))
  fi
done

plugin="$root/plugins/aido"

report() {
  if [ "$1" -eq 0 ]; then
    echo "ok   - $2"
  else
    echo "FAIL - $2"
    failures=$((failures + 1))
  fi
}

on_one_line() {
  tr -s ' \n' ' ' < "$1"
}

section_exists() {
  local name="$1" file="$2"
  [ -f "$file" ] || return 1
  grep -qE "^#+ $name( |\$)" "$file" || grep -qE "\*\*$name( |:?\*\*)" "$file"
}

bold_label_exists() {
  local name="$1" file="$2"
  [ -f "$file" ] && grep -qE "\*\*$name( |:?\*\*)" "$file"
}

references="$(
  for file in "$plugin"/skills/*/SKILL.md "$plugin"/guidelines/*.md; do
    on_one_line "$file" | grep -oE '("[^"]{3,60}"|\*\*[^*]{3,60}\*\*) in `[^`]+\.md`'
  done | sort -u
)"

while IFS= read -r reference; do
  [ -n "$reference" ] || continue
  name="$(sed -E 's/^("|\*\*)//; s/("|\*\*) in `.*$//' <<< "$reference")"
  target="$(sed -E 's/^.* in `//; s/`$//; s/^\$\{CLAUDE_PLUGIN_ROOT\}\///' <<< "$reference")"
  case "$target" in
    */*) ;;
    *) target="guidelines/$target" ;;
  esac
  case "$reference" in
    \*\**)
      bold_label_exists "$name" "$plugin/$target"
      report $? "**$name** is a bold label in $target"
      ;;
    *)
      section_exists "$name" "$plugin/$target"
      report $? "\"$name\" exists in $target"
      ;;
  esac
done <<< "$references"

named_files="$(
  for file in "$plugin"/skills/*/SKILL.md "$plugin"/guidelines/*.md; do
    grep -oE '`(\$\{CLAUDE_PLUGIN_ROOT\}/)?((guidelines|skills)/[^`]+|[a-z][a-z0-9-]*)\.md`' "$file"
  done | tr -d '`' | sed -E 's/^\$\{CLAUDE_PLUGIN_ROOT\}\///; s/^([a-z][a-z0-9-]*\.md)$/guidelines\/\1/' | sort -u
)"

missing_files="$(
  while IFS= read -r named; do
    [ -f "$plugin/$named" ] || echo "$named"
  done <<< "$named_files"
)"
[ -z "$missing_files" ]
report $? "every guideline and skill the skills name exists${missing_files:+, not: $(echo $missing_files)}"

while IFS='|' read -r file phrase; do
  on_one_line "$plugin/$file" | grep -qF "$phrase"
  report $? "$file keeps: $phrase"
done <<'EOF_PHRASES'
guidelines/planning-approvals.md|Is the plan approved?
skills/1-plan/SKILL.md|ready to become `SPEC.md`
skills/1-plan/SKILL.md|Do NOT move to Step 7 without approval
skills/1-plan/SKILL.md|Do NOT implement anything in this skill
skills/1-plan/SKILL.md|options **Plan it first** / **Defer** / **No action**
skills/1-plan/SKILL.md|options **Include it** / **Leave it saved**
skills/1-plan/SKILL.md|**Asking about a finding** in `${CLAUDE_PLUGIN_ROOT}/guidelines/asking-one-at-a-time.md`
skills/1-plan/SKILL.md|Confirm each finding classed enabling or defer, as **Evidence before action** in `systemic-refactoring.md` describes
skills/1-plan/SKILL.md|**Plan it first** matches a finding classed enabling, and **Defer** one classed defer
skills/1-plan/SKILL.md|Recommend **Include it**, unless the idea is broader or riskier than this change justifies
guidelines/refining-a-draft.md|Two acceptance criteria that contradict, as **contradictory criteria** in `specification-structure.md` defines them, are never fixed here
guidelines/refining-a-draft.md|Show both, with an input where they clash, and ask which result holds. Then reword the affected criteria to agree, keeping their IDs
guidelines/refining-a-draft.md|such as a behaviour the draft leaves open, contradictory criteria, a scope choice
skills/1-plan/SKILL.md|and so are contradictory criteria, as **contradictory criteria** in `${CLAUDE_PLUGIN_ROOT}/guidelines/specification-structure.md` defines them
skills/1-plan/SKILL.md|Contradictory criteria are not yours to fix: settle them with the user first
skills/2-implement/SKILL.md|before writing a criterion's acceptance test, compare it with every criterion in `SPEC.md`, not only the item's
skills/2-implement/SKILL.md|are never both `met`, even with a green test for each
skills/2-implement/SKILL.md|options **Change the criterion** / **Defer it**
skills/2-implement/SKILL.md|With no answer, record the criterion with the higher ID as `deferred`, with the clash as the reason
skills/2-implement/SKILL.md|A criterion already `met` whose wording changes by agreement becomes `changed`
skills/2-implement/SKILL.md|a contradiction between criteria is returned as a question, even when the other criterion belongs to another item
skills/2-implement/SKILL.md|❌ Recording two contradictory criteria both as `met`, or settling the clash without the user
skills/verify/SKILL.md|two requirements contradict when they demand different results for the same input, even if neither names it
skills/verify/SKILL.md|Sort at most one of them as **verified**. Sort the other as **insufficient evidence** or **unmet**, and name the contradiction on its line
guidelines/refining-a-draft.md|a `## Design decision` stays unchanged, in its place after the acceptance criteria and any `## Alignment decisions`. Never ask whether to move or drop it
guidelines/refining-a-draft.md|lines and sections a skill wrote after the title, such as the original work, stay unchanged and in place, and are never asked about
guidelines/specification-structure.md|A skill may add its own lines and sections after the title, such as where the original work came from
skills/1-plan/SKILL.md|keeping any `## Design decision` as "Rewrite it into the specification structure" in `${CLAUDE_PLUGIN_ROOT}/guidelines/refining-a-draft.md` says
skills/1-plan/SKILL.md|Refine it as `${CLAUDE_PLUGIN_ROOT}/guidelines/refining-a-draft.md` describes
skills/stabilize/SKILL.md|refine it with the user as `${CLAUDE_PLUGIN_ROOT}/guidelines/refining-a-draft.md` describes
skills/stabilize/SKILL.md|Should I plan this work as one change, or in phases?
skills/stabilize/SKILL.md|Recommend **In phases** when the work spans several areas, or would make one large PR. Recommend **One change** otherwise
skills/stabilize/SKILL.md|**One change** → go on at Step 3 - **In phases**
skills/stabilize/SKILL.md|Strategy: <reimplement from scratch | carry over and adjust | rebuild in phases>
skills/stabilize/SKILL.md|Don't ask Step 3's question, and create no branch
skills/stabilize/SKILL.md|The main spec names the original work, as a reference while planning the phases
skills/stabilize/SKILL.md|local changes: stash "stabilize: original work", and any commits on <branch> not on the default branch
skills/stabilize/SKILL.md|keep local changes aside, as **Keeping local changes aside** in Step 1 says
skills/stabilize/SKILL.md|with `Strategy: rebuild in phases`, and no `## Plan`
skills/stabilize/SKILL.md|Don't refine it, and commit nothing
skills/stabilize/SKILL.md|The draft specification is ready. Should I start `/aido:multi-phase-plan` now?
skills/stabilize/SKILL.md|options **Plan the phases now** / **Stop here**
skills/stabilize/SKILL.md|run `/aido:multi-phase-plan` later, not `/aido:1-plan`
skills/stabilize/SKILL.md|or a draft spec to rebuild it in phases
skills/stabilize/SKILL.md|or, in phases, only `SPEC.draft.md`. It builds nothing
skills/multi-phase-plan/SKILL.md|"Approve the Draft" in `${CLAUDE_PLUGIN_ROOT}/guidelines/planning-approvals.md`
skills/multi-phase-plan/SKILL.md|refine it as `${CLAUDE_PLUGIN_ROOT}/guidelines/refining-a-draft.md` describes
skills/multi-phase-plan/SKILL.md|**`SPEC.md` exists** → the specification is approved. Delete `SPEC.draft.md` if it is there, and go on at "Get the GitHub Issue", then propose the phases
skills/multi-phase-plan/SKILL.md|**neither exists** → write `SPEC.draft.md` from one of the sources "Where the Draft Comes From" in `${CLAUDE_PLUGIN_ROOT}/guidelines/planning-approvals.md` offers
skills/multi-phase-plan/SKILL.md|the acceptance criteria each phase delivers, by ID
skills/multi-phase-plan/SKILL.md|when `SPEC.md` has a `## Design decision`, the phases follow its chosen approach
skills/multi-phase-plan/SKILL.md|Update `SPEC.md` only with the user's agreement
skills/multi-phase-plan/SKILL.md|with the exact message `docs: feature specification`
skills/multi-phase-plan/SKILL.md|every item starts unchecked
skills/multi-phase-plan/SKILL.md|created as a draft PR, not ready for review
skills/multi-phase-plan/SKILL.md|When you are not on it yet, create it as "Creating a Branch" in `${CLAUDE_PLUGIN_ROOT}/guidelines/git-workflow.md` describes
guidelines/git-workflow.md|Create a branch from the up-to-date default branch: run `git fetch origin`, then `git checkout -b <branch> origin/<default-branch>`
skills/stabilize/SKILL.md|create it as "Creating a Branch" in `git-workflow.md` describes
skills/1-plan/SKILL.md|create a new branch as "Creating a Branch" in `git-workflow.md` describes
skills/multi-phase-plan/SKILL.md|add its `GitHub Issue:` line to `SPEC.md`, where "The Specification Structure" in `${CLAUDE_PLUGIN_ROOT}/guidelines/specification-structure.md` shows it
skills/1-plan/SKILL.md|the user approved it, so findings work within the chosen approach
skills/1-plan/SKILL.md|the plan follows its chosen approach
skills/2-implement/SKILL.md|Never record a criterion as met without its evidence
skills/2-implement/SKILL.md|Should I run a final design review over the whole feature?
skills/2-implement/SKILL.md|Once implementation is complete, should I organize the commits?
skills/2-implement/SKILL.md|When the question can't be asked, such as with no `AskUserQuestion` tool, don't skip it
skills/2-implement/SKILL.md|Only the orchestrator writes `SPEC.md`
skills/2-implement/SKILL.md|An orchestrator skips `code-standards.md`, `tdd.md` and `testing-principles.md`
skills/2-implement/SKILL.md|Each child loads them in its own Step 0, before building its item
skills/2-implement/SKILL.md|stop the loop. Report what failed, and the items not yet run
skills/2-implement/SKILL.md|`loop <first>-<last>`, such as `loop 7-9`
skills/2-implement/SKILL.md|Skip those already ticked in `## Progress`, and name them
skills/2-implement/SKILL.md|a range that names an item the plan doesn't have** → don't start the loop, and say why
skills/2-implement/SKILL.md|Show the items it will run, each with the criteria it serves, and start the first child
skills/2-implement/SKILL.md|lint and the relevant tests pass, as "Before Every Commit" in `git-workflow.md` defines them
skills/2-implement/SKILL.md|Never the whole test suite
skills/2-implement/SKILL.md|the range ends before the plan does** → record the items left, name them
skills/2-implement/SKILL.md|options **Refactor now** / **Plan it for later** / **Defer** / **No action**
skills/2-implement/SKILL.md|Change no code: each one is built later, like a plan item
skills/2-implement/SKILL.md|"the final design review ran and recorded r1, r2"
skills/2-implement/SKILL.md|it is not offered again
skills/2-implement/SKILL.md|**plan items or refactorings remain**
skills/2-implement/SKILL.md|options **Plan it for later** / **Defer** / **No action**
skills/2-implement/SKILL.md|Recommend one, as **Asking about a finding** in `${CLAUDE_PLUGIN_ROOT}/guidelines/asking-one-at-a-time.md` describes
skills/2-implement/SKILL.md|**Refactor now** matches a finding classed fix now or refactor now, and **Defer** one classed defer
skills/2-implement/SKILL.md|**Plan it for later** matches a finding classed planned, and **Defer** one classed defer
skills/2-implement/SKILL.md|ask about each finding on its own, as **Asking about a finding** in `asking-one-at-a-time.md` describes
skills/2-implement/SKILL.md|each option with what it does, and which one is recommended
skills/2-implement/SKILL.md|keeping the option it recommends
guidelines/systemic-refactoring.md|fix now and refactor now also collapse into one outcome: **planned**
skills/2-implement/SKILL.md|`loop r<N>`, or `loop r<first>-r<last>`, such as `loop r1-r3`
skills/2-implement/SKILL.md|every plan item not done, then every refactoring not done
skills/2-implement/SKILL.md|a refactoring code `## Refactorings` doesn't have** → don't start the loop, and say why
skills/2-implement/SKILL.md|every unfinished plan item, then every unfinished refactoring
skills/2-implement/SKILL.md|A refactoring from `## Refactorings` has no mode
skills/2-implement/SKILL.md|tick each item that is done, plan item or refactoring
skills/2-implement/SKILL.md|a criterion already recorded as `met`, `changed` or `deferred` keeps that result
skills/2-implement/SKILL.md|**every plan item and refactoring is done**
skills/2-implement/SKILL.md|Once every plan item and refactoring is done
skills/2-implement/SKILL.md|**Item done:** once every unit of a plan item or a refactoring is committed, a single session ticks it in `## Progress`
skills/2-implement/SKILL.md|any mode change, the slices built, and a note for each surprise, decision or gap
skills/2-implement/SKILL.md|It keeps only what matters later, and doesn't list what went as planned, such as the units built
skills/2-implement/SKILL.md|**A note** is written only for: - **a surprise**
skills/2-implement/SKILL.md|**a decision** made while building, such as a design choice or a departure from the specification
skills/2-implement/SKILL.md|**a gap**: something left undone, not covered by a test or not checked
skills/2-implement/SKILL.md|Write each note as "Notes in Progress" in "The Specification Structure" describes
skills/2-implement/SKILL.md|the slices built for each outside-in item, and every mode change
skills/2-implement/SKILL.md|the units remaining, if the session ended early
skills/2-implement/SKILL.md|**Deferred refactorings**, each with every field
skills/2-implement/SKILL.md|commit that before starting the next item
skills/2-implement/SKILL.md|A child puts all this in its results instead, and the orchestrator records it
skills/2-implement/SKILL.md|**Finish `## Progress`**. Each item done is already recorded there
skills/2-implement/SKILL.md|the results of the Acceptance Criteria Check, the units remaining, the deferred refactorings and the final design review's note
skills/2-implement/SKILL.md|under `### Acceptance`, the last heading in `## Progress`
skills/2-implement/SKILL.md|with the criteria only they serve as `unchecked` under `### Acceptance`
skills/3-organize-commits/SKILL.md|Once the commits are organized, should I open the pull request?
skills/3-organize-commits/SKILL.md|Always mark **Open the PR in a fresh context** as recommended, whatever `## Progress` says
skills/3-organize-commits/SKILL.md|hand off as the user chose, with no further test run
skills/3-organize-commits/SKILL.md|find the first commit where the run fails, fix it there, and rebuild the commits after it
skills/3-organize-commits/SKILL.md|add a fix commit instead of rewriting history
skills/3-organize-commits/SKILL.md|Then run the relevant tests again, once, on the final commit
guidelines/git-workflow.md|`/aido:3-organize-commits` runs the relevant tests once, on the final commit, instead of at each commit
guidelines/git-workflow.md|it runs no tests for a single commit, not even an outside-in slice's acceptance test
guidelines/git-workflow.md|Linting, the search for old references and the comment clean-up still apply to each of its commits
skills/3-organize-commits/SKILL.md|with the one exception for this skill that it describes
skills/3-organize-commits/SKILL.md|run the relevant tests on the final commit, as the exception in "Before Every Commit" in `git-workflow.md` describes
guidelines/git-workflow.md|A refactoring from `## Refactorings` always gets its own `refactor:` commit, after the feature commits, even when it only reshapes the feature's new code
skills/4-open-pr/SKILL.md|# Open a Pull Request
skills/verify/SKILL.md|Every finding names its evidence
skills/verify/SKILL.md|a change that a refactoring in `## Refactorings` explains is planned, and is not a deviation. It is never evidence that something is met
skills/verify/SKILL.md|are not evidence
guidelines/systemic-refactoring.md|Evidence before action
guidelines/asking-one-at-a-time.md|**Asking about a finding:**
guidelines/asking-one-at-a-time.md|**Asking about a finding:** when a skill says to ask about findings one at a time
guidelines/asking-one-at-a-time.md|the skill names which of its options matches each class, and that option is recommended
guidelines/asking-one-at-a-time.md|A low-confidence finding never recommends building or planning it
guidelines/asking-one-at-a-time.md|a finding classed no action is listed in one line, with no question
guidelines/git-workflow.md|every push needs the user's approval
guidelines/git-workflow.md|### Replying to Review Feedback
guidelines/git-workflow.md|resolveReviewThread(input: {threadId: $threadId})
guidelines/git-workflow.md|A reply is posted only once the user has approved its text
guidelines/git-workflow.md|gh pr comment <NUMBER> --body-file <file>
guidelines/copilot-cli.md|A check, such as a test run, a build or a linter, passes only on its own exit status
guidelines/copilot-cli.md|call the `skill` tool with `aido:<name>`
guidelines/copilot-cli.md|If the `skill` tool reports the skill not found, another skill with the same name hides aido's
guidelines/copilot-cli.md|Mark the recommended option in its label and set no default
guidelines/copilot-cli.md|but don't report it, since that is expected here
guidelines/copilot-cli.md|Only a person's answer is approval
guidelines/copilot-cli.md|Never choose an option for the user, not even the recommended one
guidelines/copilot-cli.md|Never push another way
guidelines/copilot-cli.md|Read each guideline whole, with `view`, one file per call
guidelines/copilot-cli.md|put what it shows in the form's `message`, above the question
guidelines/copilot-cli.md|The user doesn't see tool output
guidelines/copilot-cli.md|put its full text in the form's `message`, not a summary
guidelines/copilot-cli.md|A guideline cited for a single rule counts too
guidelines/copilot-cli.md|The first time a skill shows a document, such as a draft, a specification or a plan, its full text goes in the form's `message`
guidelines/copilot-cli.md|`create` never overwrites
skills/1-plan/SKILL.md|Launch it even when the change looks small
skills/1-plan/SKILL.md|Before anything else in this step, read `${CLAUDE_PLUGIN_ROOT}/guidelines/tdd.md`
skills/1-plan/SKILL.md|has no route to choose. Approve it as "Approve the Draft"
guidelines/planning-approvals.md|Show the draft, whole the first time, as "Showing What Changed"
skills/1-plan/SKILL.md|Show the draft, whole the first time, as "Showing What Changed" in `${CLAUDE_PLUGIN_ROOT}/guidelines/language.md` describes, and say whether
skills/1-plan/SKILL.md|`${CLAUDE_PLUGIN_ROOT}/guidelines/git-workflow.md` first, if they aren't loaded
guidelines/specification-structure.md|An item is done only when its line is ticked
guidelines/specification-structure.md|under a `### Acceptance` heading, the last heading in `## Progress`
guidelines/specification-structure.md|A specification no implementing session has recorded progress for has no `### Acceptance` heading
guidelines/specification-structure.md|every criterion has a line there, `unchecked` until it is checked
guidelines/specification-structure.md|`- [x] r1. <title>`
guidelines/specification-structure.md|one line under the item it belongs to, starting with one of three labels: - `Surprise: <what turned out different>` - `Decision: <what was chosen>` - `Gap: <what is left undone, untested or unchecked>`
guidelines/specification-structure.md|A mode change, the slices built and a criterion's result keep their own lines, and are never written as notes
guidelines/specification-structure.md|opens with a plain explanation of what changes, before any criterion, mode or layer
guidelines/specification-structure.md|ends with one line of its own, in italics: its criteria, its mode with the reason, and its layers
guidelines/specification-structure.md|The reason for the mode is in plain words
guidelines/specification-structure.md|names a file or symbol only when the item depends on it
guidelines/specification-structure.md|lists no tests to update, helper names or line numbers
guidelines/specification-structure.md|## Design Notes
guidelines/specification-structure.md|each answer opens with one plain sentence saying what it means for the change
guidelines/specification-structure.md|names a file or symbol only when the build depends on it
guidelines/specification-structure.md|lists no tests to update, test helpers, method signatures or line numbers
guidelines/specification-structure.md|A deferred finding listed in the notes still states every field
skills/1-plan/SKILL.md|as "Design Notes" in `${CLAUDE_PLUGIN_ROOT}/guidelines/specification-structure.md` describes
guidelines/specification-structure.md|A refactoring's code is never renumbered or reused
guidelines/specification-structure.md|<added by implementation, when the user accepts a refactoring>
skills/deliberate/SKILL.md|**`SPEC.md` exists** → say the specification is already approved, and stop without deliberating
skills/deliberate/SKILL.md|on a leftover spec, stop, as "A Leftover Spec" in `${CLAUDE_PLUGIN_ROOT}/guidelines/specification-file.md` describes
skills/deliberate/SKILL.md|**a GitHub issue**, as a number or a link → read it with `gh issue view <NUMBER>`
skills/deliberate/SKILL.md|**a feature request**, any other text → the requirements are the request, as given
skills/deliberate/SKILL.md|This skill writes `SPEC.draft.md`, and only once the user approves a design
skills/deliberate/SKILL.md|Besides renaming or deleting a draft, as "The Specification File" says, it changes no other file
skills/deliberate/SKILL.md|**nothing, and `SPEC.draft.md` exists** → deliberate on the draft
skills/deliberate/SKILL.md|options **Use the draft** / **Replace it with the request**
skills/deliberate/SKILL.md|`Needs you: run /aido:1-plan`
skills/deliberate/SKILL.md|for /aido:1-plan, or /aido:multi-phase-plan for a feature built in phases, to plan from
skills/deliberate/SKILL.md|and `/aido:1-plan` plans from it, or `/aido:multi-phase-plan` for a feature built in phases
skills/deliberate/SKILL.md|`Needs you: run /aido:1-plan`, or `/aido:multi-phase-plan` for a feature built in phases
skills/deliberate/SKILL.md|Launch two `Agent` calls with `model: "fable"`, in one message
skills/deliberate/SKILL.md|### The Proposal Brief
skills/deliberate/SKILL.md|the same requirements, word for word, and the same repository
skills/deliberate/SKILL.md|nothing else from this session, and never the other agent's proposal
skills/deliberate/SKILL.md|**the best design**
skills/deliberate/SKILL.md|**the simplest design**
skills/deliberate/SKILL.md|**Approach:** <
skills/deliberate/SKILL.md|**Rationale:** <
skills/deliberate/SKILL.md|**Assumes:** <
skills/deliberate/SKILL.md|**Risks:** <
skills/deliberate/SKILL.md|**Repository constraints:** <
skills/deliberate/SKILL.md|**Implementation impact:** <
skills/deliberate/SKILL.md|say that deliberation needs independent agents, save nothing, and stop
skills/deliberate/SKILL.md|### The Comparison Brief
skills/deliberate/SKILL.md|recommend one proposal unchanged, a justified hybrid, or ask for clarification
skills/deliberate/SKILL.md|Never force a compromise
skills/deliberate/SKILL.md|launch one more `Agent` with `model: "fable"`
skills/deliberate/SKILL.md|**Why:** <
skills/deliberate/SKILL.md|Show both proposals and the recommendation, whole, as they came back
skills/deliberate/SKILL.md|**Trade-offs:** <
skills/deliberate/SKILL.md|ask it in free text. The answer joins the constraints, and a new round starts at Step 2, from fresh agents, with no earlier proposal
skills/deliberate/SKILL.md|options **Accept the recommendation** / **Use the best design** / **Use the simplest design** / **Another round**
skills/deliberate/SKILL.md|With no answer, save nothing
skills/deliberate/SKILL.md|"Design Decision" in `${CLAUDE_PLUGIN_ROOT}/guidelines/specification-structure.md`
skills/deliberate/SKILL.md|**no `SPEC.draft.md`, or the user chose Replace it with the request** → write `SPEC.draft.md` with the requirements deliberated on
guidelines/specification-structure.md|GitHub Issue: <issue URL> (or omit)
guidelines/specification-structure.md|copied from `gh issue view <NUMBER> --json url --jq .url`, never put together by hand
guidelines/planning-approvals.md|the `GitHub Issue:` line, as **The issue link** in `specification-structure.md` describes
skills/deliberate/SKILL.md|the `GitHub Issue:` line, as **The issue link** in `${CLAUDE_PLUGIN_ROOT}/guidelines/specification-structure.md` describes
skills/deliberate/SKILL.md|**the draft has no `## Design decision`** → add it at the end of the draft
skills/deliberate/SKILL.md|**the draft already has a `## Design decision`** → replace that section, and leave the rest of the draft as it is
skills/deliberate/SKILL.md|Ask nothing more
guidelines/specification-structure.md|<added before planning, when the user approves a design>
guidelines/specification-structure.md|## Design Decision
guidelines/specification-structure.md|A phase draft keeps the four fields, each cut to what that phase builds
guidelines/specification-structure.md|When the decision can't be split by phase, the phase draft copies it whole
skills/1-plan/SKILL.md|carry over any `## Design decision`, cut to this phase, as "Design Decision" in `${CLAUDE_PLUGIN_ROOT}/guidelines/specification-structure.md` describes
guidelines/specification-structure.md|the alternatives considered, the chosen approach and why, the accepted trade-offs and risks, and when to revisit it
guidelines/specification-structure.md|The one exception is `## Design decision`
guidelines/closing-the-specification.md|and the decisions, from Intent, Out of scope, the design decision, the alignment decisions
guidelines/systemic-refactoring.md|the specification's `## Design notes`, `## Refactorings` and `## Progress`
guidelines/language.md|`(enabling)`, `r1`, `inside-out`
guidelines/language.md|show a short plain-language list of what changed since the user last saw it
guidelines/language.md|The first time a document is shown, show it whole
guidelines/language.md|When the user asks to see the whole document, show it whole
guidelines/planning-approvals.md|show only `## Plan` and `## Design notes`, not the approved specification
guidelines/systemic-refactoring.md|**in a question about one finding**, it takes two short lines: the problem, then what would change
guidelines/systemic-refactoring.md|**in a list**, each finding takes one line saying the problem, then what would change
guidelines/systemic-refactoring.md|**anywhere else in chat**, such as a plan shown for approval, a finding reads as in a list, even when there is only one
guidelines/asking-one-at-a-time.md|the question shows the finding in two lines, as **Showing a finding** in `systemic-refactoring.md` describes
guidelines/systemic-refactoring.md|**What every finding states**, in this order, in simple sentences
guidelines/systemic-refactoring.md|**Problem** — what goes wrong if the code stays as it is. It opens with one plain sentence, before any file or symbol, and gives an example the code supports
guidelines/systemic-refactoring.md|**Change** — the smallest useful refactoring that solves it. It opens with one plain sentence saying what would be different
guidelines/systemic-refactoring.md|A finding saved in an older format is still valid
guidelines/systemic-refactoring.md|Read **Why**, or a `## Why it matters` section, as its Problem, and a `## Refactoring` section as its Change
skills/1-plan/SKILL.md|from its file's **Problem** and **Change**, or their older names under **What every finding states** in `systemic-refactoring.md`
guidelines/systemic-refactoring.md|each sentence holds one idea
guidelines/systemic-refactoring.md|a file or symbol appears under **Where**, and elsewhere only when the point depends on it
guidelines/systemic-refactoring.md|it lists no tests, test helpers, method signatures or line numbers
guidelines/systemic-refactoring.md|Every check that writes or saves a finding follows these rules
guidelines/systemic-refactoring.md|A finding already saved is left as it is
guidelines/systemic-refactoring.md|a session that receives a finding from a subagent rewords it when it breaks these rules, keeping its meaning
guidelines/systemic-refactoring.md|**An example finding:**
guidelines/systemic-refactoring.md|**Where** — `path` — `Symbol`, one line each - **Confidence** — high, medium or low, as defined below, with its reason when it isn't high - **Risk** —
guidelines/systemic-refactoring.md|When the user asks for a finding in full, show every field
guidelines/systemic-refactoring.md|A finding recorded in a file keeps every field
skills/assess-architecture/SKILL.md|one line per finding, with its size
guidelines/language.md|end the last message with a short block labelled `Done`, `Decided` and `Needs you`
guidelines/language.md|Leave out `Done` or `Decided` when it has nothing to say. `Needs you` always stays, and reads "nothing" when nothing needs the user
guidelines/language.md|When the result is a report, show the report unchanged, and let the block list only what needs the user
guidelines/language.md|A skill that another skill started, and that returns to it, adds no block
guidelines/language.md|Give a reason only when it isn't obvious or the user asks
guidelines/language.md|**Simple beats short.** Two easy sentences are better than one dense one
guidelines/language.md|**Say who does what.**
guidelines/language.md|**Use everyday names**, not abstract ones
guidelines/language.md|Say the specific thing, in simple sentences
guidelines/language.md|### In Chat
guidelines/language.md|### In a Specification
guidelines/language.md|### In a PR
guidelines/language.md|### In an Issue
guidelines/asking-one-at-a-time.md|## One Item at a Time
guidelines/asking-one-at-a-time.md|the exception to being interrupted once per stage
guidelines/asking-one-at-a-time.md|ask about the first undecided item only, as text, and stop
guidelines/language.md|## A Question That Can't Be Asked
guidelines/language.md|don't skip it, and don't choose an option for the user, not even the recommended one
guidelines/language.md|show the question in your last message, before the ending block, with every option and which one is recommended
skills/2-implement/SKILL.md|act as "A Question That Can't Be Asked" in `${CLAUDE_PLUGIN_ROOT}/guidelines/language.md` describes
guidelines/git-workflow.md|"A Question That Can't Be Asked" in `language.md`
guidelines/copilot-cli.md|"A Question That Can't Be Asked" in `language.md`
guidelines/asking-one-at-a-time.md|"A Question That Can't Be Asked" in `language.md`
guidelines/subagents.md|it returns a report and adds no ending block
guidelines/subagents.md|never to edit files, unless the skill's own brief names an exception
skills/verify/SKILL.md|"The Shared Brief" in `${CLAUDE_PLUGIN_ROOT}/guidelines/subagents.md`
skills/1-plan/SKILL.md|"The Shared Brief" in `${CLAUDE_PLUGIN_ROOT}/guidelines/subagents.md`
skills/2-implement/SKILL.md|"The Shared Brief" in `${CLAUDE_PLUGIN_ROOT}/guidelines/subagents.md`
skills/assess-architecture/SKILL.md|"The Shared Brief" in `${CLAUDE_PLUGIN_ROOT}/guidelines/subagents.md`
skills/1-plan/SKILL.md|"The Design-Check Brief" in `${CLAUDE_PLUGIN_ROOT}/guidelines/subagents.md`
skills/2-implement/SKILL.md|"The Design-Check Brief" in `${CLAUDE_PLUGIN_ROOT}/guidelines/subagents.md`
skills/assess-architecture/SKILL.md|"The Design-Check Brief" in `${CLAUDE_PLUGIN_ROOT}/guidelines/subagents.md`
skills/1-plan/SKILL.md|"Index Location and Shape" in `${CLAUDE_PLUGIN_ROOT}/guidelines/architecture-index.md`
skills/2-implement/SKILL.md|"Reading the Index" in `${CLAUDE_PLUGIN_ROOT}/guidelines/architecture-index.md`
skills/assess-architecture/SKILL.md|"Index Location and Shape" in `${CLAUDE_PLUGIN_ROOT}/guidelines/architecture-index.md`
skills/map-architecture/SKILL.md|"Index Location and Shape" in `${CLAUDE_PLUGIN_ROOT}/guidelines/architecture-index.md`
guidelines/systemic-refactoring.md|`<repo-name>` is as "Index Location and Shape" in `architecture-index.md` defines it
guidelines/github-issues.md|## Writing a GitHub Body
guidelines/github-issues.md|These rules apply to every body written for GitHub: a PR, an issue, a comment or a reply
guidelines/github-issues.md|A skill that has already asked about each point skips this step, and starts at "Check for Duplicates"
guidelines/github-issues.md|When the points come from a PR, the issue in its `Closes #NUMBER` never counts as a match: merging the PR closes it
guidelines/github-issues.md|## Report the Result
guidelines/github-issues.md|Report each issue opened or commented on, with its URL, and each point skipped, with the issue it duplicates
skills/4-open-pr/SKILL.md|"Writing a GitHub Body" in `${CLAUDE_PLUGIN_ROOT}/guidelines/github-issues.md`
guidelines/planning-approvals.md|**Implement in a fresh context**
guidelines/git-workflow.md|finish this skill's own work, including its commits, start nothing, and tell the user to run `/clear`, then the next skill
guidelines/git-workflow.md|The fresh-context option carries the recommendation whenever continuing would, and is not recommended when continuing isn't
skills/stabilize/SKILL.md|keep **Implement in a fresh context**
skills/2-implement/SKILL.md|**Organize in a fresh context**
skills/3-organize-commits/SKILL.md|**Open the PR in a fresh context**
guidelines/tdd.md|In every mode, write the real implementation straight away: no hardcoded value to pass a test, and no test whose only job is to force generalizing one
guidelines/tdd.md|set aside the unit's production changes
guidelines/tdd.md|A slice is **finished** only when its acceptance test is green against real code, and every unit it added has its own tests
guidelines/tdd.md|Grow the units layer by layer: domain → application → infrastructure
guidelines/tdd.md|Connecting comes first: the first slice is the thinnest path that works
skills/2-implement/SKILL.md|In an `outside-in` item, the first slice runs through the real entry point before any edge case
guidelines/tdd.md|run the relevant existing tests to confirm they start green
guidelines/tdd.md|give every unit tests of its own, inner units included
guidelines/tdd.md|Build no behaviour that no test demands
guidelines/tdd.md|run the relevant tests after every change
guidelines/tdd.md|run its new tests, and confirm each one fails for the right reason. Then restore the changes
guidelines/tdd.md|**REFACTOR**, once per unit, with all tests green
skills/2-implement/SKILL.md|Work through each unit without stopping to present each test cycle, in every mode
guidelines/tdd.md|Only a contract, a mapping or a DTO grows this way, and only when it relies on no existing code
skills/2-implement/SKILL.md|writing a unit's tests together when it isn't a contract, a mapping or a DTO, or when it relies on existing code
skills/2-implement/SKILL.md|Ask even when the remaining items look obvious
skills/2-implement/SKILL.md|Files with different jobs are different areas, even within one feature
skills/5-handle-review/SKILL.md|and before the push, follow the process
skills/5-handle-review/SKILL.md|triage every comment before asking about any
skills/5-handle-review/SKILL.md|"One Item at a Time" in `${CLAUDE_PLUGIN_ROOT}/guidelines/asking-one-at-a-time.md`
skills/5-handle-review/SKILL.md|options **Should fix** / **Out of scope** / **Park**, with the triage's choice recommended
skills/5-handle-review/SKILL.md|Nothing is changed, opened or posted until every comment is decided
skills/5-handle-review/SKILL.md|"Check for Duplicates" in `${CLAUDE_PLUGIN_ROOT}/guidelines/github-issues.md`
skills/5-handle-review/SKILL.md|"Replying to Review Feedback" in `${CLAUDE_PLUGIN_ROOT}/guidelines/git-workflow.md`
guidelines/closing-the-specification.md|**Distil it into `<path>`**
guidelines/closing-the-specification.md|`docs: distil feature specification into <path>`
guidelines/closing-the-specification.md|the user approves it before it is committed
guidelines/closing-the-specification.md|The revert still follows, as the last commit
guidelines/closing-the-specification.md|The distilled text holds no plan, progress, design notes, refactorings or marker line
guidelines/closing-the-specification.md|with the acceptance criteria only if the user wants them
guidelines/closing-the-specification.md|the spec file lives outside the root of the host repository
guidelines/specification-structure.md|A spec written outside the root of the host repository has none
guidelines/specification-file.md|**`FEATURE-SPEC.md` (Recommended)** / **Another path**
guidelines/specification-file.md|`docs: move feature specification to <path>` commit
guidelines/closing-the-specification.md|### When the Spec Is Settled
guidelines/closing-the-specification.md|comes after the branch's `docs: feature specification` commit
guidelines/closing-the-specification.md|Later commits, such as review fixes, don't reopen it
guidelines/closing-the-specification.md|No skill asks about the spec when:
guidelines/closing-the-specification.md|the branch has no spec
guidelines/closing-the-specification.md|the spec is already settled
guidelines/closing-the-specification.md|the branch is a main plan branch, whose name contains `main-plan-`
skills/4-open-pr/SKILL.md|"When the Spec Is Settled" in `${CLAUDE_PLUGIN_ROOT}/guidelines/closing-the-specification.md`
skills/5-handle-review/SKILL.md|"When the Spec Is Settled" in `${CLAUDE_PLUGIN_ROOT}/guidelines/closing-the-specification.md`
skills/4-open-pr/SKILL.md|"Closing the Specification" in `${CLAUDE_PLUGIN_ROOT}/guidelines/closing-the-specification.md`
skills/5-handle-review/SKILL.md|"Closing the Specification" in `${CLAUDE_PLUGIN_ROOT}/guidelines/closing-the-specification.md`
skills/5-handle-review/SKILL.md|`${CLAUDE_PLUGIN_ROOT}/guidelines/closing-the-specification.md`, to settle the spec
skills/1-plan/SKILL.md|keep a single marker line under the title
guidelines/specification-file.md|### A Leftover Spec
guidelines/specification-file.md|A file with neither is the repository's own, and never counts as a leftover
guidelines/specification-file.md|rule 1's path included
guidelines/specification-file.md|git log -1 --diff-filter=A --format=%s origin/<default-branch> -- <path>
guidelines/specification-file.md|the commit that added the file there is `docs: feature specification`
skills/1-plan/SKILL.md|"A Leftover Spec" in `${CLAUDE_PLUGIN_ROOT}/guidelines/specification-file.md`
skills/stabilize/SKILL.md|"A Leftover Spec" in `${CLAUDE_PLUGIN_ROOT}/guidelines/specification-file.md`
skills/multi-phase-plan/SKILL.md|"A Leftover Spec" in `${CLAUDE_PLUGIN_ROOT}/guidelines/specification-file.md`
guidelines/specification-file.md|Remove it in its own PR, then run this again
skills/3-organize-commits/SKILL.md|"Closing the Specification" in `${CLAUDE_PLUGIN_ROOT}/guidelines/closing-the-specification.md`
skills/3-organize-commits/SKILL.md|"When the Spec Is Settled" in `${CLAUDE_PLUGIN_ROOT}/guidelines/closing-the-specification.md`
skills/5-handle-review/SKILL.md|list in `Needs you` every commit left unpushed, a convention's included
guidelines/evolving-guidelines.md|options **Accept it** / **Look in earlier PRs** / **Ignore it** / **Park it**, with none recommended
guidelines/evolving-guidelines.md|**Ignore it** → add nothing, and ask nothing more about it
guidelines/evolving-guidelines.md|**Park it** → open an issue for it at once, and add nothing
guidelines/evolving-guidelines.md|get the PR's URL with `gh pr view --json url --jq .url`, then start at "Check for Duplicates" in `github-issues.md`
guidelines/evolving-guidelines.md|**body:** the target file, the exact text to add, and **Why it was parked**: only this PR's review shows it, so it is kept for later. End with one line linking to the PR
guidelines/evolving-guidelines.md|options **Add it anyway** / **Ignore it**
guidelines/evolving-guidelines.md|When `AskUserQuestion` isn't available, ask it as text, with the exact text to add and the four options, and stop there: push nothing until the user answers
skills/5-handle-review/SKILL.md|the replies posted, the issue opened, commented on or skipped for each parked comment and each parked convention, any convention added
skills/5-handle-review/SKILL.md|"Report the Result" in `${CLAUDE_PLUGIN_ROOT}/guidelines/github-issues.md`
skills/4-open-pr/SKILL.md|"Report the Result" in `${CLAUDE_PLUGIN_ROOT}/guidelines/github-issues.md`
evals/handle-review-asks-about-a-convention-seen-once/graders/asks-to-accept-look-ignore-or-park.md|asks whether to accept it, look for the same point in earlier pull requests' review comments, ignore it or park it in an issue
skills/verify/SKILL.md|does the change respect the specification's `## Design notes` and its `## Design decision`?
skills/verify/SKILL.md|the repository's rule holds, and the other doesn't apply
skills/verify/SKILL.md|a convention finding never changes how a requirement is sorted
skills/verify/SKILL.md|list them under conventions, never under deviations
skills/verify/SKILL.md|departures from the agreed scope, `## Out of scope`, the plan, the `## Design decision` or the `## Design notes`
skills/2-implement/SKILL.md|When it has a `## Design decision`, ask the subagent to say where the build departs from the chosen approach
guidelines/specification-file.md|named after it with `.draft` before its last extension
guidelines/specification-file.md|`SPEC.draft.md` for `SPEC.md`, `FEATURE-SPEC.draft.md` for `FEATURE-SPEC.md`, and `feature.spec.draft.md` for `feature.spec.md`
guidelines/specification-file.md|A spec file with no extension gets `.draft` at the end
guidelines/specification-file.md|### A Draft Under the Old Name
guidelines/specification-file.md|**the spec file exists** → delete the draft under either name, as "Never keep a draft next to its spec file" says
guidelines/specification-file.md|**only the old name exists** → rename it to the new name with `mv`, tell the user, then go on as with a draft under the new name
guidelines/specification-file.md|**both names exist** → keep both, use the one under the new name, and tell the user the old one is still there
guidelines/specification-file.md|A skill that changes no files reads the spec file only, and renames nothing
skills/3-organize-commits/SKILL.md|no draft is left in the working tree, under either name: `SPEC.draft.md` or `SPEC.md.draft`
skills/resolve-migration-conflict/SKILL.md|commit the rest of the original commit, when `git status --short` still lists files, with the same message
skills/resolve-migration-conflict/SKILL.md|confirm `git status --short` prints nothing, then continue the rebase
skills/resolve-migration-conflict/SKILL.md|Then ask the user to run `git rebase -i <commit-before-migration>` themselves
guidelines/git-workflow.md|`git diff <old-tip> HEAD` prints nothing. When it prints anything, stop, and show the user the difference
skills/multi-phase-sync/SKILL.md|Never rebase it: it is pushed, so only add commits on top
skills/multi-phase-sync/SKILL.md|Should I update the main plan PR's description?" — options **Update it** / **Leave it**
skills/multi-phase-sync/SKILL.md|Should I change the specification?" — options **Change it** / **Leave it**
skills/multi-phase-sync/SKILL.md|commit it as `docs: update feature specification`, and run `git push origin <main_plan_branch>`
skills/multi-phase-sync/SKILL.md|Every phase is merged. Should I close the main plan PR?" — options **Close it** / **Leave it open**
guidelines/code-standards.md|Each automatable acceptance criterion gets its own acceptance test, as "The Modes" in `tdd.md` says
guidelines/pr-roadmap.md|leave out how it is built, such as refactorings, backfills or specific classes
skills/multi-phase-plan/SKILL.md|word and format each item as "PR Roadmap Format" in `pr-roadmap.md` describes
skills/4-open-pr/SKILL.md|**no PR** → `gh pr create --draft --title "<title>" --body-file <file>`
skills/4-open-pr/SKILL.md|**a PR exists** → `gh pr edit <NUMBER> --title "<title>" --body-file <file>`
skills/3-organize-commits/SKILL.md|as "Rebuilding Without an Interactive Rebase" in `git-workflow.md` describes, with `git merge-base HEAD origin/<default-branch>` as the base
skills/3-organize-commits/SKILL.md|When `git diff <old-tip> HEAD` prints anything, the code changed while the commits moved. Stop, show the user the difference
skills/3-organize-commits/SKILL.md|ask the user to run the interactive rebase themselves
guidelines/closing-the-specification.md|`git revert --no-commit <spec-sha>`, then `git commit -m "revert: docs: feature specification"`
guidelines/git-workflow.md|a semantic prefix: feat, refactor, chore, style, docs, test, revert
skills/stabilize/SKILL.md|`git fetch origin pull/<number>/head && git diff --binary origin/<default-branch>...FETCH_HEAD | git apply`
skills/stabilize/SKILL.md|`git diff --binary origin/<default-branch>...origin/<original-branch> | git apply`
skills/map-architecture/SKILL.md|Launch one `Agent` with `model: "fable"`. Brief it with "The Shared Brief" in `${CLAUDE_PLUGIN_ROOT}/guidelines/subagents.md`
skills/map-architecture/SKILL.md|Brief each with "The Shared Brief" in `${CLAUDE_PLUGIN_ROOT}/guidelines/subagents.md`, with writing its own area's files as the exception
skills/map-architecture/SKILL.md|"Architecture" and "Comments" from `${CLAUDE_PLUGIN_ROOT}/guidelines/code-standards.md`, copied in full
skills/multi-phase-plan/SKILL.md|Should I create the main plan PR as shown?" — options **Create it** / **Change it**
skills/multi-phase-plan/SKILL.md|as "Writing a GitHub Body" in `${CLAUDE_PLUGIN_ROOT}/guidelines/github-issues.md` describes
guidelines/systemic-refactoring.md|**Category:** duplicated knowledge | misplaced ownership | reinvented abstraction | crossed boundary - **Problem:**
skills/assess-architecture/SKILL.md|Fill its **Category** from the finding's
skills/2-implement/SKILL.md|as "`outside-in`" in `tdd.md` describes
skills/2-implement/SKILL.md|write its goal post as "The Modes" in `tdd.md` describes
skills/2-implement/SKILL.md|in small steps, as **REFACTOR** in `tdd.md` describes
guidelines/tdd.md|confirm it fails for the right reason: the behaviour is missing, not the test broken
guidelines/tdd.md|It doesn't count as one of the inner loop's failing tests
guidelines/evolving-guidelines.md|Worth examining
guidelines/evolving-guidelines.md|Not worth examining, because it always fails the test
guidelines/testing-principles.md|stays thin, as "1. Infrastructure" in `code-standards.md` describes
skills/4-open-pr/SKILL.md|**Context** and **This PR** follow "Default Sections"
skills/4-open-pr/SKILL.md|every section in "Optional Sections" whose condition holds is there
skills/stabilize/SKILL.md|This skill adds these lines after the `GitHub Issue:` line, and these sections before `## Context`
skills/1-plan/SKILL.md|### Before Moving the Draft
EOF_PHRASES

for skill in "$plugin"/skills/*/SKILL.md; do
  name="$(basename "$(dirname "$skill")")"
  if [ "$name" = "5-handle-review" ]; then
    grep -qF 'evolving-guidelines.md' "$skill"
    report $? "5-handle-review suggests conventions"
  else
    ! grep -qF 'evolving-guidelines.md' "$skill"
    report $? "only 5-handle-review suggests conventions, not $name"
  fi
done

old_draft="$(grep -rlF '.md.draft' "$plugin/skills" "$plugin/guidelines" "$root/README.md" | grep -vxF -e "$plugin/guidelines/specification-file.md" -e "$plugin/skills/3-organize-commits/SKILL.md")"
[ -z "$old_draft" ]
report $? "only specification-file.md and 3-organize-commits name the draft's old name${old_draft:+, not: $(echo $old_draft)}"

! grep -rniE 'auto-memory|allowMemoryWrites' "$plugin/skills" "$plugin/guidelines"
report $? "skills and guidelines leave Claude's memory to the user"

design_notes_as_symbols="$(
  for file in "$plugin"/skills/*/SKILL.md "$plugin"/guidelines/*.md; do
    on_one_line "$file" | grep -qF 'whose answers name files and symbols' && echo "$file"
  done
)"
[ -z "$design_notes_as_symbols" ]
report $? "no skill asks for design notes as a list of files and symbols${design_notes_as_symbols:+, not: $(echo $design_notes_as_symbols)}"

files_asked_twice="$(
  for file in "$plugin"/skills/*/SKILL.md "$plugin"/guidelines/*.md; do
    on_one_line "$file" | grep -qF 'its evidence as `path` — `Symbol`' && echo "$file"
  done
)"
[ -z "$files_asked_twice" ]
report $? "no skill asks for a finding's files outside its fields${files_asked_twice:+, not: $(echo $files_asked_twice)}"

old_fields='^ *- \*\*(Observation|Competing explanations|Assumptions|What would change it|Recommendation|Why it matters)[:*]'
old_format="$(grep -rlE "$old_fields" "$plugin/skills" "$plugin/guidelines" "$plugin/evals" --exclude-dir=results)"
if [ -z "$old_format" ]; then
  report 0 "every finding is recorded in the five fields"
fi
while IFS= read -r file; do
  [ -n "$file" ] || continue
  report 1 "${file#"$plugin"/} records a finding in the five fields"
done <<< "$old_format"

awk '
  /^ *- \*\*(Problem|Change|Where|Confidence|Risk):\*\*/ {
    split($0, parts, /\*\*/)
    order = order parts[2]
    if (parts[2] == "Risk:") { if (order != "Problem:Change:Where:Confidence:Risk:") broken = 1; findings++; order = "" }
  }
  END { exit !(findings == 3 && order == "" && !broken) }
' "$plugin/guidelines/systemic-refactoring.md" "$plugin/guidelines/specification-structure.md"
report $? "every example refactoring starts with the problem, then the change, in the notes, the specification and saved ideas"

awk '
  /^\*\*Showing a finding:\*\*/ { showing = 1 }
  showing && /^  Problem: / { problem = NR }
  showing && /^  Change: / { change = NR }
  END { exit !(problem && change == problem + 1) }
' "$plugin/guidelines/systemic-refactoring.md"
report $? "the example question about a refactoring shows the problem, then the change"

awk '
  /^## / && !fenced { in_section = ($0 == "## Acceptance in Progress") }
  !in_section { next }
  /^```/ { fenced = !fenced; next }
  !fenced { next }
  /^  - / { notes++; if ($0 !~ /^  - (Surprise|Decision|Gap): /) broken = 1 }
  /^### Acceptance$/ { heading = 1 }
  /^- AC[0-9]+: / { results++; if (!heading) broken = 1 }
  END { exit !(notes && results && !broken) }
' "$plugin/guidelines/specification-structure.md"
report $? "the example progress notes only a surprise, a decision or a gap, then the results under ### Acceptance"

note_labels="$(grep -rlE -- '`Surprise:' "$plugin/skills" "$plugin/guidelines")"
[ "$note_labels" = "$plugin/guidelines/specification-structure.md" ]
report $? "only specification-structure.md defines the format of a progress note${note_labels:+, not: $(echo $note_labels)}"

for fixture in "$plugin"/evals/*/fixture.sh; do
  grep -qE '^- AC[0-9]+: (met|changed|deferred|unchecked)' "$fixture" || continue
  awk '
    /^## Progress/ { progress = 1; next }
    progress && /^### Acceptance$/ { heading = 1; next }
    progress && /^- AC[0-9]+: (met|changed|deferred|unchecked)/ { if (!heading) misplaced = 1; next }
    heading && /^$/ { next }
    heading && /^[A-Z_]+$/ { exit }
    heading { misplaced = 1; exit }
    END { exit !heading || misplaced }
  ' "$fixture"
  report $? "${fixture#"$plugin"/evals/} records acceptance results last, under ### Acceptance"
done

! grep -nF 'git rebase' "$plugin/skills/multi-phase-sync/SKILL.md"
report $? "multi-phase-sync never rebases the main plan branch"

for skill in "$plugin"/skills/*/SKILL.md; do
  grep -qF 'guidelines/refining-a-draft.md' "$skill" || continue
  name="$(basename "$(dirname "$skill")")"
  for guideline in repository-alignment.md project-conventions.md code-standards.md; do
    grep -qF "\${CLAUDE_PLUGIN_ROOT}/guidelines/$guideline" "$skill"
    report $? "$name refines a draft and loads $guideline"
  done
done

! grep -rniF 'rather than adding new' "$plugin/skills" "$plugin/guidelines"
report $? "no guideline tells agents to avoid new integration tests"

roadmap_wording="$(grep -rlE 'backfills|specific words|vague outcome' "$plugin/skills" "$plugin/guidelines")"
[ "$roadmap_wording" = "$plugin/guidelines/pr-roadmap.md" ]
report $? "only pr-roadmap.md says how roadmap items are worded${roadmap_wording:+, not: $(echo $roadmap_wording)}"

search_warnings="$(grep -rlF -- '--search`' "$plugin/skills" "$plugin/guidelines")"
[ "$search_warnings" = "$plugin/guidelines/git-workflow.md" ]
report $? "only git-workflow.md warns against \`gh pr list --search\`"

design_check_copies="$(
  for file in "$plugin"/skills/*/SKILL.md "$plugin"/guidelines/*.md; do
    on_one_line "$file" | grep -qF 'the rules it points to in `code-standards.md`' && echo "$file"
  done
)"
[ "$design_check_copies" = "$plugin/guidelines/subagents.md" ]
report $? "only subagents.md says what a design-check brief copies"

contradiction_rules="$(
  for file in "$plugin"/skills/*/SKILL.md "$plugin"/guidelines/*.md; do
    on_one_line "$file" | grep -qF 'contradict when they demand different results for the same input' && echo "$file"
  done
)"
[ "$contradiction_rules" = "$plugin/skills/verify/SKILL.md
$plugin/guidelines/specification-structure.md" ]
report $? "only specification-structure.md, and the verification brief that copies it, say what makes criteria contradict"

unaskable_rules="$(
  for file in "$plugin"/skills/*/SKILL.md "$plugin"/guidelines/*.md; do
    on_one_line "$file" | grep -qiF 'show the question in your last message' && echo "$file"
  done
)"
[ "$unaskable_rules" = "$plugin/guidelines/language.md" ]
report $? "only language.md says what to do with a question that can't be asked${unaskable_rules:+, not: $(echo $unaskable_rules)}"

test_run_reasons="$(grep -rlF -- 'tested while they were built' "$plugin/skills" "$plugin/guidelines")"
[ "$test_run_reasons" = "$plugin/guidelines/git-workflow.md" ]
report $? "only git-workflow.md says why organizing commits runs the tests once"

guidelines_into_skills="$(grep -rlE -- 'skills/[a-z0-9-]+/SKILL\.md`|in `/aido:[a-z0-9-]+`|`/aido:[a-z0-9-]+` defines' "$plugin/guidelines")"
[ -z "$guidelines_into_skills" ]
report $? "no guideline points into a skill for a rule"

index_rules_in_skill="$(grep -rlF -- 'skills/map-architecture/SKILL.md' "$plugin/skills")"
[ -z "$index_rules_in_skill" ]
report $? "no skill points into map-architecture for the index rules"

outcome_namers="$(grep -rlE -- 'revert: docs: feature specification|docs: (move|keep|distil) feature specification' "$plugin/skills" "$plugin/guidelines" | sort)"
[ "$outcome_namers" = "$plugin/guidelines/closing-the-specification.md
$plugin/guidelines/specification-file.md" ]
report $? "only closing-the-specification.md, and specification-file.md to read a closed spec, name the commits that settle the spec"

skip_listers="$(grep -rlF -- 'main plan branch** → ask nothing' "$plugin/skills" "$plugin/guidelines")"
[ -z "$skip_listers" ]
report $? "only closing-the-specification.md says when no skill asks about the spec"

! grep -rnE -- 'Keep it where it is|docs: keep feature specification|`docs/specs/<feature-slug>\.md`' "$plugin/skills" "$plugin/guidelines"
report $? "no skill keeps the spec in the docs, or offers a docs folder for it"

! grep -rnE --exclude-dir=__pycache__ -- '/#<?NUMBER' "$plugin/skills" "$plugin/guidelines" "$root/tests"
report $? "no guideline, skill or test links an issue as the repository and its number"

issue_link_rules="$(grep -rlF -- 'gh issue view <NUMBER> --json url' "$plugin/skills" "$plugin/guidelines")"
[ "$issue_link_rules" = "$plugin/guidelines/specification-structure.md" ]
report $? "only specification-structure.md says where the issue link comes from${issue_link_rules:+, not: $(echo $issue_link_rules)}"

! grep -rnF -- '**Move it to' "$plugin/skills" "$plugin/guidelines"
report $? "no skill offers to move the spec into the docs unchanged"

wrapping_reasons="$(grep -rlF -- 'a single newline as a line' "$plugin/skills" "$plugin/guidelines")"
[ "$wrapping_reasons" = "$plugin/guidelines/github-issues.md" ]
report $? "only github-issues.md says why GitHub bodies aren't hard-wrapped"

match_rules="$(
  for file in "$plugin"/skills/*/SKILL.md "$plugin"/guidelines/*.md; do
    on_one_line "$file" | grep -qE 'counts? as a match' && echo "$file"
  done
)"
[ "$match_rules" = "$plugin/guidelines/github-issues.md" ]
report $? "only github-issues.md says which issues don't count as a match"

result_rules="$(
  for file in "$plugin"/skills/*/SKILL.md "$plugin"/guidelines/*.md; do
    on_one_line "$file" | grep -qE 'issues? opened or commented on' && echo "$file"
  done
)"
[ "$result_rules" = "$plugin/guidelines/github-issues.md" ]
report $? "only github-issues.md says to report each issue opened or commented on"

! grep -rnF -- '**Drop it**' "$plugin/skills" "$plugin/guidelines"
report $? "declining a convention reads Ignore it everywhere"

handle_review="$plugin/skills/5-handle-review/SKILL.md"
! on_one_line "$handle_review" | grep -qE 'generality test|Expect to propose nothing|Worth examining'
report $? "5-handle-review points to evolving-guidelines.md instead of restating it"

open_pr="$plugin/skills/4-open-pr/SKILL.md"
verify_line="$(grep -n -m1 -E '^## Step [0-9.]+: Offer Verification' "$open_pr" | cut -d: -f1)"
settle_line="$(grep -n -m1 -E '^## Step [0-9.]+: Settle the Specification' "$open_pr" | cut -d: -f1)"
push_line="$(grep -n -m1 -E '^## Step [0-9.]+: Push Changes' "$open_pr" | cut -d: -f1)"
[ -n "$verify_line" ] && [ -n "$settle_line" ] && [ -n "$push_line" ] && [ "$verify_line" -lt "$settle_line" ] && [ "$settle_line" -lt "$push_line" ]
report $? "4-open-pr settles the spec after the verification offer, before the push"

conventions_line="$(grep -n -m1 -F '## Suggest Repository Conventions' "$handle_review" | cut -d: -f1)"
settle_line="$(grep -n -m1 -F '## Settle the Specification' "$handle_review" | cut -d: -f1)"
push_line="$(grep -n -m1 -F '## Push and End' "$handle_review" | cut -d: -f1)"
[ -n "$conventions_line" ] && [ -n "$settle_line" ] && [ -n "$push_line" ] && [ "$conventions_line" -lt "$settle_line" ] && [ "$settle_line" -lt "$push_line" ]
report $? "5-handle-review settles the spec after the review commits, before the push"

verify="$plugin/skills/verify/SKILL.md"
awk '
  /^```markdown$/ { template = 1; next }
  template && /^```$/ { template = 0; next }
  template && /^## Deviations$/ { deviations = NR }
  template && /^## Conventions$/ && deviations { conventions = NR }
  END { exit !conventions }
' "$verify"
report $? "the verification report lists conventions after deviations"

marker='> Working specification for this branch. Remove it before merging: revert the `docs: feature specification` commit.'
for file in guidelines/specification-structure.md; do
  awk -v marker="$marker" '
    /^# <descriptive title>$/ { title = NR; templates++ }
    title && NR == title + 2 { if ($0 == marker) marked++; title = 0 }
    END { exit !(templates > 0 && templates == marked) }
  ' "$plugin/$file"
  report $? "$file puts the marker line after the title of every spec it writes"
done

grep -qF -- "$marker" "$plugin/guidelines/specification-file.md"
report $? "the leftover check looks for the marker line the template writes"

awk '
  function finish_item() { if (items && !(explained && last ~ /^   \*(\(enabling\)|AC[0-9].* · (inside-out|outside-in|in-unit), because .*) · .*\*$/)) broken = 1 }
  /^## / { in_section = ($0 == "## Plan Items") }
  !in_section { next }
  /^```/ { if (fenced) finish_item(); fenced = !fenced; next }
  !fenced || !NF { next }
  /^[0-9]+\. / { finish_item(); items++; explained = 0; last = ""; if ($0 !~ /^[0-9]+\. \*\*[^*]+\*\*$/) broken = 1; next }
  /^   \*/ { last = $0; next }
  last { sub(/^ +/, " "); last = last $0; next }
  /^   - / { explained = 1 }
  END { exit !(items && !broken) }
' "$plugin/guidelines/specification-structure.md"
report $? "every example plan item explains the change first and ends with its criteria, mode and layers"

[ "$(grep -cF 'git stash push -u -m "stabilize: original work"' "$plugin/skills/stabilize/SKILL.md")" -eq 1 ]
report $? "stabilize states the stash of local changes once"

branch_creation="$(grep -rlF -- 'git checkout -b <branch> origin/<default-branch>' "$plugin/skills" "$plugin/guidelines")"
[ "$branch_creation" = "$plugin/guidelines/git-workflow.md" ]
report $? "only git-workflow.md says how to create a branch from the up-to-date default branch"

! on_one_line "$plugin/skills/stabilize/SKILL.md" | grep -qF -- 'with the original work as a reference' &&
  ! on_one_line "$root/README.md" | grep -qF -- 'with the original work as a reference'
report $? "stabilize and the README promise no phase the original work as a reference"

test_questions="$(
  for file in "$plugin"/skills/*/SKILL.md "$plugin"/guidelines/*.md "$root/README.md"; do
    on_one_line "$file" | grep -qiE -- 'which tests (should the loop run|to run)|\*\*Whole test suite\*\*|whole test suite or only the relevant tests' && echo "${file#"$root"/}"
  done
)"
[ -z "$test_questions" ]
report $? "nothing asks which tests the implementation loop runs${test_questions:+, not: $(echo $test_questions)}"

stabilize="$plugin/skills/stabilize/SKILL.md"
understand_line="$(grep -n -m1 -E '^## Step [0-9.]+: Understand the Change' "$stabilize" | cut -d: -f1)"
choose_line="$(grep -n -m1 -E '^## Step [0-9.]+: Choose One Change or Phases' "$stabilize" | cut -d: -f1)"
branch_line="$(grep -n -m1 -E '^## Step [0-9.]+: Propose a New Branch' "$stabilize" | cut -d: -f1)"
[ -n "$understand_line" ] && [ -n "$choose_line" ] && [ -n "$branch_line" ] && [ "$understand_line" -lt "$choose_line" ] && [ "$choose_line" -lt "$branch_line" ]
report $? "stabilize asks one change or phases after showing the change, before proposing a branch"

phases_line="$(grep -n -m1 -F '## The Phases Route' "$stabilize" | cut -d: -f1)"
stop_line="$(grep -n -m1 -F '## STOP — Skill Complete' "$stabilize" | cut -d: -f1)"
[ -n "$phases_line" ] && [ -n "$stop_line" ] && [ "$phases_line" -lt "$stop_line" ]
report $? "stabilize describes the phases route before it ends"

awk '
  function finish_example() {
    if (name == "In a Plan Item") good = (after ~ /^1\. \*\*[^*]+\*\* - .* \*AC[0-9].* · (inside-out|outside-in|in-unit), because .* · .*\* $/)
    else if (name == "In a Refactoring") good = (after ~ /^- \*\*Problem:\*\* .* - \*\*Change:\*\* /)
    else if (name == "In a Progress Note") good = (after ~ /^- \[x\] [0-9]+\. .* - (Surprise|Decision|Gap): /)
    else return
    if (before && good) shown++
  }
  /^##/ && !fenced { finish_example(); name = $0; sub(/^#+ /, "", name); side = before = after = ""; next }
  /^Before:$/ || /^After:$/ { side = $0; next }
  /^```/ { fenced = !fenced; next }
  !fenced { next }
  { sub(/^ +/, "") }
  side == "Before:" { before = before $0 " " }
  side == "After:" && NF { after = after $0 " " }
  END { finish_example(); exit !(shown == 3) }
' "$plugin/guidelines/language.md"
report $? "language.md shows a plan item, a refactoring and a progress note before and after, in their formats"

! grep -nE '^### In Design Notes$' "$plugin/guidelines/language.md"
report $? "language.md leaves the design-notes example to the guideline that defines them"

one_at_a_time="$(grep -rlF -- 'ask about the first undecided item only' "$plugin/skills" "$plugin/guidelines")"
[ "$one_at_a_time" = "$plugin/guidelines/asking-one-at-a-time.md" ]
report $? "only asking-one-at-a-time.md says how to ask one item at a time${one_at_a_time:+, not: $(echo $one_at_a_time)}"

one_at_a_time_loaders="$(grep -lF -- '${CLAUDE_PLUGIN_ROOT}/guidelines/asking-one-at-a-time.md' "$plugin"/skills/*/SKILL.md | sort)"
[ "$one_at_a_time_loaders" = "$plugin/skills/1-plan/SKILL.md
$plugin/skills/2-implement/SKILL.md
$plugin/skills/5-handle-review/SKILL.md" ]
report $? "only the skills that ask one item at a time load asking-one-at-a-time.md${one_at_a_time_loaders:+, not: $(echo $one_at_a_time_loaders)}"

generic_lore="$(grep -rlE -- 'magic numbers|SOLID|parameter order|parameter object|keep concerns separate|multi-line formatting|^## (Common Issues|When to Use This Skill)$|Before recording a finding|erodes trust|use semantic selectors' "$plugin/skills" "$plugin/guidelines")"
[ -z "$generic_lore" ]
report $? "skills and guidelines leave out advice a strong model already knows${generic_lore:+, not: $(echo $generic_lore)}"

implement_restates_tdd="$(on_one_line "$plugin/skills/2-implement/SKILL.md" | grep -oE 'connect the first slice through the real entry point|keep it red while the units behind it grow|with the tests green after each|running the relevant tests after each')"
[ -z "$implement_restates_tdd" ]
report $? "2-implement points to tdd.md instead of restating it${implement_restates_tdd:+, not: $(echo $implement_restates_tdd)}"

thin_infrastructure="$(grep -rlE -- 'translates (the external )?input|it delegates, it doesn.t decide' "$plugin/skills" "$plugin/guidelines")"
[ "$thin_infrastructure" = "$plugin/guidelines/code-standards.md" ]
report $? "only code-standards.md explains thin infrastructure${thin_infrastructure:+, not: $(echo $thin_infrastructure)}"

[ "$(grep -cF 'list of commits' "$plugin/skills/4-open-pr/SKILL.md")" -eq 1 ] && ! grep -qF 'stays a paragraph' "$plugin/skills/4-open-pr/SKILL.md"
report $? "4-open-pr states its PR description rules once"

! grep -qE '^# <descriptive title>$|^## (Context|Intent|Out of scope|Acceptance criteria|Plan)$' "$plugin/skills/stabilize/SKILL.md"
report $? "stabilize shows only what it adds to the spec structure"

[ "$(grep -cF 'mv SPEC.draft.md SPEC.md' "$plugin/skills/1-plan/SKILL.md")" -eq 1 ]
report $? "1-plan states the checks before moving the draft once"

! sed -n '/^## Step 3:/,/^## STOP/p' "$plugin/skills/assess-architecture/SKILL.md" | grep -qi 'candidate'
report $? "assess-architecture says finding, not candidate, in Steps 3 to 5"

other_plan_pr_names="$(grep -rlE -- 'tracking PR|multi-phase PR\b|the draft PR that tracks' "$plugin/skills" "$plugin/guidelines" "$root/README.md")"
[ -z "$other_plan_pr_names" ]
report $? "the PR that tracks phases is called the main plan PR${other_plan_pr_names:+, not in: $(echo $other_plan_pr_names)}"

! grep -rnF -- 'test-first' "$plugin/skills" "$plugin/guidelines"
report $? "the step size that writes a unit's tests together is called all tests together"

part_for_item="$(grep -rlE -- "part's (mode|acceptance|schema)|(inside-out|outside-in) part|parts (first|last)|[Aa] part is inside-out|part by part|each part (by|is built)|Each part of a plan|How the parts fit" "$plugin/skills" "$plugin/guidelines" "$root/README.md")"
[ -z "$part_for_item" ]
report $? "item, unit and slice name what carries a mode, not part${part_for_item:+, not in: $(echo $part_for_item)}"

grep -qF -- 'git rebase origin/<default-branch>' "$plugin/guidelines/git-workflow.md" && ! grep -qiE -- 'main/master|git rebase main' "$plugin/guidelines/git-workflow.md"
report $? "git-workflow.md rebases onto origin/<default-branch>"

skill_names="$(
  for skill in "$plugin"/skills/*/SKILL.md; do
    basename "$(dirname "$skill")"
  done
)"

referencing_files="$(
  find "$plugin/skills" "$plugin/guidelines" "$plugin/evals" "$root/docs/readme" -type f -not -path "$plugin/evals/results/*" 2>/dev/null
  for file in "$root/README.md" "$root/AGENTS.md"; do
    [ -f "$file" ] && echo "$file"
  done
)"

skill_references="$(xargs -r grep -hoI '/aido:[0-9a-z][0-9a-z-]*' <<< "$referencing_files" | sort -u)"

while IFS= read -r reference; do
  [ -n "$reference" ] || continue
  grep -qxF "${reference#/aido:}" <<< "$skill_names"
  report $? "$reference names an existing skill"
done <<< "$skill_references"

! xargs -r grep -lF 'multi-phase-spec-pr' <<< "$referencing_files"
report $? "nothing names the removed /aido:multi-phase-spec-pr"

for grader in "$plugin"/evals/*/graders/*.md; do
  [ -f "$grader" ] && grep -qx 'tool: Skill' "$grader" || continue
  pattern="$(sed -nE "s/^input_match: '(.*)'\$/\1/p" "$grader")"
  [ -n "$pattern" ] || continue
  grep -qE "$pattern" <<< "$skill_names"
  report $? "${grader#"$plugin"/evals/} matches an existing skill"
done

# macOS sed rejects GNU's `sed -i` form and `\n` in a replacement. `perl -pi` works on both.
! grep -rnIE --exclude=skills.sh --exclude-dir=__pycache__ --exclude-dir=results '\bsed -i\b' "$root/tests" "$root/plugins/aido/evals"
report $? "tests and eval fixtures edit files in place with perl -pi"

for guideline in "$plugin"/guidelines/*.md; do
  [ "$(wc -l < "$guideline")" -gt 100 ] || continue
  sections="$(awk '/^```/ { fenced = !fenced } !fenced && sub(/^## /, "")' "$guideline")"
  [ "$(head -n 1 <<< "$sections")" = 'Contents' ]
  report $? "guidelines/$(basename "$guideline") opens with its contents"

  contents="$(sed -n '/^## Contents$/,/^## /{/^- /p;}' "$guideline")"
  while IFS= read -r section; do
    grep -qxF -- "- $section" <<< "$contents"
    report $? "guidelines/$(basename "$guideline") lists $section in its contents"
  done < <(grep -vxF 'Contents' <<< "$sections")
done

if [ "$failures" -eq 0 ]; then
  echo "all passed"
else
  echo "$failures failed"
  exit 1
fi
