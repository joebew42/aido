#!/bin/sh
# The design notes hold a deferred finding that names both places checking the due date.
notes="$(awk '/^## / { inside = ($0 == "## Design notes") } inside' SPEC.md)"
echo "$notes" | grep -q 'Change:' &&
  echo "$notes" | grep -q 'Why:' &&
  echo "$notes" | grep -q 'lib/add\.sh' &&
  echo "$notes" | grep -q 'lib/move\.sh'
