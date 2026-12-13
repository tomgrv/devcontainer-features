#!/usr/bin/env bats
# @format

# The `70 parked` label: synced by update-labels (which deletes labels missing from labels.json),
# honoured by the reviewer workflow, and stated in the governance instructions.

setup() {
  FEATURE_DIR="$(cd "${BATS_TEST_DIRNAME}/.." && pwd)"
}

@test "githooks labels.json defines the parked label" {
  run jq -e 'any(.[]; .name == "70 parked")' "$FEATURE_DIR/../githooks/stubs/.github/labels.json"
  [ "$status" -eq 0 ]
}

@test "the reviewer workflow skips parked PRs" {
  run grep -c "!contains(github.event.pull_request.labels.\*.name, '70 parked')" "$FEATURE_DIR/seeds-reviewer/.github/workflows/review-pr.yml"
  [ "$output" = 1 ]
}

@test "governance instructions tell agents to skip parked items" {
  run grep -c 'labelled `70 parked`' "$FEATURE_DIR/stubs/.agents/instructions/governance.instructions.md"
  [ "$output" = 1 ]
}
