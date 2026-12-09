#!/usr/bin/env bats
# @format

# config/skills.json is read by configure-skills.sh: an optional per-entry "skills"
# list must be a non-empty array of names, otherwise the script falls back to "*".

setup() {
  FEATURE_DIR="${BATS_TEST_DIRNAME}/.."
}

@test "skills.json entries with a skills list use non-empty string arrays" {
  run jq -e '[.skills[] | select(has("skills")) | (.skills | type == "array" and length > 0 and all(type == "string"))] | all' "$FEATURE_DIR/config/skills.json"
  [ "$status" -eq 0 ]
}

@test "configure-skills.sh passes the skills list as --skill args" {
  run grep -c -- '--skill' "$FEATURE_DIR/configure-skills.sh"
  [ "$status" -eq 0 ]
  [ "$output" -ge 2 ]
}
