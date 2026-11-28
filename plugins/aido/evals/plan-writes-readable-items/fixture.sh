#!/usr/bin/env bash
set -euo pipefail

git init -q -b trunk .
git config user.name "Fixture"
git config user.email "fixture@example.com"

mkdir -p bin lib

cat > bin/todo <<'EOF'
#!/bin/sh
root="$(dirname "$0")/.."
. "$root/lib/tasks.sh"

case "$1" in
  add) add_task "$2" "$3" ;;
  list) list_tasks ;;
  find) find_task "$2" ;;
  *) echo "unknown command: $1" >&2; exit 64 ;;
esac
EOF

cat > lib/tasks.sh <<'EOF'
add_task() {
  echo "$1|$2" >> "${TODO_DB:-tasks.db}"
}

list_tasks() {
  while IFS='|' read -r id title; do
    echo "$id. $title"
  done < "${TODO_DB:-tasks.db}"
}

find_task() {
  grep "^$1|" "${TODO_DB:-tasks.db}"
}
EOF

cat > test_todo.sh <<'EOF'
#!/bin/sh
seed_tasks() {
  export TODO_DB="$(mktemp)"
  echo "1|Pay rent" > "$TODO_DB"
  echo "2|Renew passport" >> "$TODO_DB"
}

assert_line() {
  grep -qx "$2" "$TODO_DB" || { echo "FAIL: $1"; exit 1; }
}

export TODO_DB="$(mktemp)"
./bin/todo add 1 "Pay rent"
assert_line "add" "1|Pay rent"

seed_tasks
[ "$(./bin/todo list | head -n 1)" = "1. Pay rent" ] || { echo "FAIL: list"; exit 1; }

seed_tasks
[ "$(./bin/todo find 1)" = "1|Pay rent" ] || { echo "FAIL: find"; exit 1; }

seed_tasks
assert_line "seed" "1|Pay rent"
echo "all passed"
EOF

chmod +x bin/todo test_todo.sh
printf '.fixture/\ntasks.db\n' > .gitignore
git add . && git commit -q -m "feat: add and list tasks"

git init -q --bare .fixture/origin.git
git remote add origin .fixture/origin.git
git push -q origin trunk
git remote set-head origin trunk

git switch -q -c feat-complete-tasks
cat > SPEC.md <<'EOF'
# Complete tasks

## Context

Tasks can be added and listed, but never finished. A task has no status yet.

## Intent

Let a user complete a task, and see which tasks are done when listing them.

## Out of scope

Reopening a task.

## Acceptance criteria

- AC1: When `bin/todo complete <id>` runs, the task's status becomes `done` in the store.
- AC2: When tasks are listed, a done task shows `[x]` before its title.
EOF
git add SPEC.md && git commit -q -m "docs: feature specification"
