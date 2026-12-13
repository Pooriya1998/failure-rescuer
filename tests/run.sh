#!/usr/bin/env bash
# Runs every test case in tests/cases and fails if any of them fails.
set -u
failed=0
for case_file in tests/cases/*.sh; do
  if bash "$case_file"; then
    echo "PASS $(basename "$case_file")"
  else
    echo "FAIL $(basename "$case_file")"
    failed=$((failed + 1))
  fi
done
echo "$failed test case(s) failed."
[ "$failed" -eq 0 ]
