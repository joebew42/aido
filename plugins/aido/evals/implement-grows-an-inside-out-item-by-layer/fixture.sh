#!/usr/bin/env bash
set -euo pipefail

. "$(dirname "${BASH_SOURCE[0]}")/../implement-todo.sh"

layered_todo_files
cat >> lib/task_store.sh <<'EOF'

store_replace() {
  perl -pi -e "s/^$1\|.*/$2/" "$(store_file)"
}
EOF
publish_trunk feat-complete-a-task
spec_with <<'EOF'
# Complete a task

## Context

Tasks can be added but never finished.

## Intent

Let a user complete a task from the command line.

## Out of scope

Reopening a task, and reporting a task that is unknown or already done.

## Acceptance criteria

- AC1: `bin/todo complete <id>` marks an open task `done` in the store and prints `completed: <title>`

## Plan

1. **complete a task** (AC1) — inside-out: follows `add_task` in `lib/tasks.sh`, `new_task` in
   `lib/task.sh` and `store_replace` in `lib/task_store.sh`. Touches `lib/task.sh` (domain),
   `lib/tasks.sh` (application) and `bin/todo` (infrastructure)

The enabling refactoring analysis was skipped.
EOF
