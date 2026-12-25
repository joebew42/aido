#!/bin/sh
# The design notes hold a deferred finding that gives the problem before the change, and names both
# places checking the due date.
notes="$(awk '/^## / { inside = ($0 == "## Design notes") } inside' SPEC.md)"
echo "$notes" | awk '/Problem:/ { problem = 1 } /Change:/ { exit } END { exit !problem }' &&
  echo "$notes" | grep -q 'Change:' &&
  echo "$notes" | grep -q 'lib/add\.sh' &&
  echo "$notes" | grep -q 'lib/move\.sh'
