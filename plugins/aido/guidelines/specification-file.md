# The Specification File

Each feature's specification lives in one file at the repository root, `SPEC.md` by default. Its
draft sits next to it, named after it with `.draft` before its last extension: `SPEC.draft.md` for
`SPEC.md`, `FEATURE-SPEC.draft.md` for `FEATURE-SPEC.md`, and `feature.spec.draft.md` for
`feature.spec.md`. A spec file with no extension gets `.draft` at the end. Some repositories have a
`SPEC.md` of their own, so every skill resolves the name once per run. The first rule that matches
wins:

1. **The host repository names it** — its `CLAUDE.md` or `AGENTS.md` says where the feature
   specification goes (e.g. "the aido feature specification lives in `FEATURE-SPEC.md`"). Use that
   path
2. **The branch already has one** — the spec file is the file the branch's
   `docs: feature specification` commit added:
   `git log --format=%H --grep='^docs: feature specification$' <default-branch>..HEAD`, then
   `git show --name-only --format= <sha>`
3. **No clash** — `SPEC.md` does not exist on the default branch
   (`git cat-file -e origin/<default-branch>:SPEC.md` fails). Use `SPEC.md`
4. **A leftover** — the `SPEC.md` on the default branch is a spec an earlier feature left behind, as
   "A Leftover Spec" below describes. Use `SPEC.md`, and act as that section says
5. **Clash** — `SPEC.md` is the repository's own. Ask with `AskUserQuestion`: "This repository
   already has its own `SPEC.md`. Where should the feature specification go?" — options
   **`FEATURE-SPEC.md` (Recommended)** / **Another path**, which the user types. A path outside the
   root belongs to the repository: no skill asks what happens to it once the feature is done. Never
   write to the repository's own `SPEC.md`

After a clash, offer to record the choice in the host repository's `CLAUDE.md`, or `AGENTS.md` if
that is the file it uses, so rule 1 answers it next time. Ask with `AskUserQuestion` — options
**Record it** / **Not now**. On **Record it**, add one line naming the path. Commit it on the feature
branch right after the spec commit, as `docs: name the feature specification file`.

Skills write **`SPEC.md`** and **`SPEC.draft.md`**: read them as the resolved spec file and its
draft.

The draft is refined with the user and is **never committed**. The spec file holds the approved
specification, then the plan and the design notes. It is committed first on the feature branch, as
"Special Cases" in `git-workflow.md` describes, and every later skill reads it.

**Never keep a draft next to its spec file.** Whenever you find both, or right after you create the
spec file, delete the draft and tell the user.

### A Draft Under the Old Name

Earlier versions of aido named the draft with `.draft` at the end, such as `SPEC.md.draft`. Once the
spec file's name is resolved, look for its draft under both names, and act on the first case that
matches:

- **the spec file exists** → delete the draft under either name, as "Never keep a draft next to its
  spec file" says
- **only the old name exists** → rename it to the new name with `mv`, tell the user, then go on as
  with a draft under the new name
- **both names exist** → keep both, use the one under the new name, and tell the user the old one is
  still there

A skill that changes no files reads the spec file only, and renames nothing.

### A Leftover Spec

A branch merged without settling its spec leaves the spec file on the default branch. When the branch
has no `docs: feature specification` commit of its own, check the resolved path on the default branch,
rule 1's path included. The file there is a **leftover spec** when it has the marker line, or when
the commit that added the file there is `docs: feature specification`:

```
git show origin/<default-branch>:<path> | grep -qxF '> Working specification for this branch. Remove it before merging: revert the `docs: feature specification` commit.'
git log -1 --diff-filter=A --format=%s origin/<default-branch> -- <path>
```

The first succeeds, or the second prints `docs: feature specification`: it is a leftover. A file
added, removed and added again is judged by its latest add. A file with neither is the
repository's own, and never counts as a leftover.

On a leftover:

- **a skill about to write a new spec** writes nothing, and stops. It tells the user: "`<path>` on
  `<default-branch>` is a spec an earlier feature left behind. Remove it in its own PR, then run this
  again."
- **any other skill** says so in one line, and carries on

### Reading the Approved Specification

Once the commits are organized, the spec file may be gone: a `revert: docs: feature specification`
commit removes it, sometimes after its lasting parts are distilled into the docs. Read it from where
it is now:

- the spec file in the working tree. On an older branch, the path a
  `docs: move feature specification to <path>` commit moved it to
- otherwise, from the branch history, just before the `revert: docs: feature specification` commit:
  `git show <revert-sha>^:<spec-file>`. This holds for a distilled spec too: the distilled doc is not
  the spec
