#!/usr/bin/env bash
set -euo pipefail

. "$(dirname "${BASH_SOURCE[0]}")/../implement-todo.sh"

git init -q -b trunk .
git config user.name "Fixture"
git config user.email "fixture@example.com"

mkdir -p bin lib

cat > bin/todo <<'SCRIPT'
#!/bin/sh
root="$(dirname "$0")/.."
. "$root/lib/store.sh"
. "$root/lib/add.sh"
. "$root/lib/move.sh"

case "$1" in
  add) add_task "$2" "$3" "$4" ;;
  move) move_task "$2" "$3" ;;
  list) list_tasks ;;
  *) echo "unknown command: $1" >&2; exit 64 ;;
esac
SCRIPT

cat > lib/store.sh <<'SCRIPT'
store_file() {
  echo "${TODO_DB:-tasks.db}"
}

today() {
  echo "${TODO_TODAY:-$(date +%Y-%m-%d)}"
}

list_tasks() {
  cat "$(store_file)"
}

set_due_date() {
  awk -F'|' -v id="$1" -v due="$2" 'BEGIN { OFS = "|" } $1 == id { $3 = due } { print }' "$(store_file)" > "$(store_file).tmp"
  mv "$(store_file).tmp" "$(store_file)"
}
SCRIPT

cat > lib/add.sh <<'SCRIPT'
add_task() {
  due_day="$(echo "$3" | tr -d -)"
  if [ "$due_day" -lt "$(today | tr -d -)" ]; then
    echo "due date is in the past" >&2
    return 1
  fi
  echo "$1|$2|$3" >> "$(store_file)"
}
SCRIPT

cat > lib/move.sh <<'SCRIPT'
move_task() {
  due_day="$(echo "$2" | tr -d -)"
  if [ "$due_day" -le "$(today | tr -d -)" ]; then
    echo "due date is in the past" >&2
    return 1
  fi
  set_due_date "$1" "$2"
}
SCRIPT

cat > test_todo.sh <<'SCRIPT'
#!/bin/sh
export TODO_DB="$(mktemp)"
export TODO_TODAY="2026-10-10"

./bin/todo add 1 "Pay rent" 2026-10-20
grep -qx "1|Pay rent|2026-10-20" "$TODO_DB" || { echo "FAIL: add"; exit 1; }

./bin/todo add 2 "Renew passport" 2026-10-01 2> /dev/null && { echo "FAIL: add in the past"; exit 1; }

./bin/todo move 1 2026-10-25
grep -qx "1|Pay rent|2026-10-25" "$TODO_DB" || { echo "FAIL: move"; exit 1; }

./bin/todo move 1 2026-10-01 2> /dev/null && { echo "FAIL: move to the past"; exit 1; }

echo "all passed"
SCRIPT

chmod +x bin/todo test_todo.sh
printf '.fixture/\ntasks.db\n' > .gitignore
publish_trunk feat-copy-a-task

spec_with <<'SPEC'
# Copy a task

## Context

Tasks can be added and moved to another day. A task that comes back must be typed again.

## Intent

Let a user copy a task to another due date.

## Out of scope

Copying several tasks at once, and changing what adding or moving a task accepts.

## Acceptance criteria

- AC1: When `bin/todo copy <id> <new-id> <date>` runs, a task with the same title and the new date is stored.
- AC2: When the date of a copy is before today, the copy is refused and nothing is stored.
SPEC
