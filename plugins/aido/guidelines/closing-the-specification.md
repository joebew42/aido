# Closing the Specification

The spec file lives as long as its branch. Before the branch is merged, the skill that settles it asks
what happens to it. The answer becomes the branch's **last** commit, the **outcome commit**.

### When the Spec Is Settled

No skill asks about the spec when:

- the branch has no spec
- the spec is already settled
- the branch is a main plan branch, whose name contains `main-plan-`. Its spec stays for the phases
- the spec file lives outside the root of the host repository. It belongs to the repository, which
  decides what happens to it

The spec is **settled** when an outcome commit comes after the branch's `docs: feature specification`
commit, found by rule 2 of "The Specification File" in `specification-file.md`:

```
git log --format=%s -E --grep='^(revert: docs: feature specification$|docs: move feature specification to )' <spec-sha>..HEAD
```

Any line it prints means settled: a revert, or an older move commit. The outcome commit is
the last commit when it is made. Later commits, such as review fixes, don't reopen it.

### Settling It

By default, **revert** it. The specification then stays in the branch history, but leaves no file
behind. What lasts beyond the branch, such as the problem and the decisions, can be **distilled**
into the repository's docs first. The plan and the progress describe one moment, and are never kept.

**Find where a distilled doc would belong**, in this order:

1. the host repository's `CLAUDE.md` or `AGENTS.md`: a place they name for specifications, design
   documents, decision records or other docs
2. an existing documentation folder, such as `docs/specs/`, `docs/design/`, `docs/adr/` or `docs/`.
   Name and place the file the way the files already there are. An existing doc on the same topic
   counts too
3. no documentation folder → offer only the default and a path the user types

Name a new file after the feature, in the folder's own style, such as
`docs/specs/shared-todo-lists.md`. Never overwrite an existing file: distilling into one adds to it.

**Ask** with `AskUserQuestion`: "What should happen to `SPEC.md` once the feature is done?" —
options:

- **Revert it (Recommended)** — the last commit is `revert: docs: feature specification`
- **Distil it into `<path>`** — one option per place found above, up to two. Each description says
  why that place fits, and that the spec itself is still reverted
- the user can always type a different path to distil into

The answer gives the last commits:

- **revert** → `revert: docs: feature specification`, made with
  `git revert --no-commit <spec-sha>`, then `git commit -m "revert: docs: feature specification"`.
  `<spec-sha>` is the commit found by rule 2 of "The Specification File" in
  `specification-file.md`. Git's own subject, `Revert "..."`, breaks the commit message format, so
  never let `git revert` commit
- **distil** → write the distilled text, then show it whole and ask with `AskUserQuestion` —
  options **Approve it** / **Adjust it** / **Revert only**, so the user approves it before it is
  committed. In the same call, ask whether to include the acceptance criteria — options **Leave them
  out** / **Include them**. Commit it as `docs: distil feature specification into <path>`. The revert
  still follows, as the last commit, and is the outcome commit

**The distilled text** states the problem, from Context, and the decisions, from Intent, Out of
scope, the design decision, the alignment decisions and the key decisions in `## Progress`, with the
acceptance criteria only if the user wants them. It follows `language.md`, and reads as the repository's doc, not as a
spec. The distilled text holds no plan, progress, design notes, refactorings or marker line.
