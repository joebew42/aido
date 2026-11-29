#!/usr/bin/env bash
set -euo pipefail

git init -q -b trunk .
git config user.name "Fixture"
git config user.email "fixture@example.com"

mkdir -p bin lib

cat > bin/todo <<'SCRIPT'
#!/bin/sh
root="$(dirname "$0")/.."
. "$root/lib/tasks.sh"
. "$root/lib/format.sh"

case "$1" in
  add) add_task "$2" "$3" ;;
  list) list_tasks ;;
  find) find_task "$2" ;;
  rename) rename_task "$2" "$3" ;;
  *) echo "unknown command: $1" >&2; exit 64 ;;
esac
SCRIPT

cat > lib/tasks.sh <<'SCRIPT'
store() {
  echo "${TODO_DB:-tasks.db}"
}

task_line() {
  echo "$1|$2"
}

read_tasks() {
  cat "$(store)"
}

write_tasks() {
  printf '%s\n' "$1" > "$(store)"
}

add_task() {
  task_line "$1" "$2" >> "$(store)"
}

find_task() {
  grep "^$1|" "$(store)"
}

rename_task() {
  write_tasks "$(read_tasks | while IFS='|' read -r id title; do
    if [ "$id" = "$1" ]; then task_line "$id" "$2"; else task_line "$id" "$title"; fi
  done)"
}

list_tasks() {
  read_tasks | while IFS='|' read -r id title; do
    format_task "$id" "$title"
  done
}
SCRIPT

cat > lib/format.sh <<'SCRIPT'
format_task() {
  echo "$1. $2"
}
SCRIPT

cat > test_todo.sh <<'SCRIPT'
#!/bin/sh
seed_tasks() {
  export TODO_DB="$(mktemp)"
  echo "1|Pay rent" > "$TODO_DB"
  echo "2|Renew passport" >> "$TODO_DB"
}

assert_line() {
  grep -qx "$2" "$TODO_DB" || { echo "FAIL: $1"; exit 1; }
}

assert_output() {
  [ "$2" = "$3" ] || { echo "FAIL: $1"; exit 1; }
}

export TODO_DB="$(mktemp)"
./bin/todo add 1 "Pay rent"
assert_line "add" "1|Pay rent"

seed_tasks
assert_output "list" "$(./bin/todo list | head -n 1)" "1. Pay rent"

seed_tasks
assert_output "find" "$(./bin/todo find 1)" "1|Pay rent"

seed_tasks
./bin/todo rename 2 "Renew ID card"
assert_line "rename" "2|Renew ID card"
assert_line "rename keeps the others" "1|Pay rent"
echo "all passed"
SCRIPT

chmod +x bin/todo test_todo.sh
printf '.fixture/\ntasks.db\n' > .gitignore
git add . && git commit -q -m "feat: add, list, find and rename tasks"

git init -q --bare .fixture/origin.git
git remote add origin .fixture/origin.git
git push -q origin trunk
git remote set-head origin trunk

git switch -q -c feat-complete-tasks
cat > SPEC.md <<'SPEC'
# Complete tasks

## Context

Tasks can be added, listed, found and renamed, but never finished. A task has no status yet.

## Intent

Let a user complete a task, and see which tasks are done when listing them.

## Out of scope

Reopening a task.

## Acceptance criteria

- AC1: When `bin/todo complete <id>` runs, the task's status becomes `done` in the store.
- AC2: When tasks are listed, a done task shows `[x]` before its title.
SPEC
git add SPEC.md && git commit -q -m "docs: feature specification"
