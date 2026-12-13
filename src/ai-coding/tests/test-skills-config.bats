#!/usr/bin/env bats
# @format

# config/skills.json is read by configure-skills.sh: an optional per-entry "skills"
# list must be a non-empty array of names, otherwise the script falls back to "*".

setup() {
  FEATURE_DIR="$(cd "${BATS_TEST_DIRNAME}/.." && pwd)"
  STUBS="$BATS_TEST_TMPDIR/stubs"
  REPO="$BATS_TEST_TMPDIR/repo"
  mkdir -p "$STUBS" "$REPO"
  git -C "$REPO" init -q
  # zz-* helpers and npx are stubbed: npx logs its argv and answers `skills list --json` from $LIST_JSON.
  printf '#!/bin/sh\necho "source=%s"\n' "$FEATURE_DIR" >"$STUBS/zz-context"
  printf '#!/bin/sh\nexit 0\n' >"$STUBS/zz-log"
  cat >"$STUBS/npx" <<'STUB'
#!/bin/sh
echo "$*" >>"$NPX_LOG"
case "$*" in
  *"list --json"*) cat "$LIST_JSON" ;;
esac
STUB
  chmod +x "$STUBS"/*
  export NPX_LOG="$BATS_TEST_TMPDIR/npx.log" LIST_JSON="$BATS_TEST_TMPDIR/list.json"
  : >"$NPX_LOG"
  echo '[]' >"$LIST_JSON"
}

run_script() {
  (cd "$REPO" && PATH="$STUBS:$PATH" sh "$FEATURE_DIR/configure-skills.sh")
}

@test "skills.json entries with a skills list use non-empty string arrays" {
  run jq -e '[.skills[] | select(has("skills")) | (.skills | type == "array" and length > 0 and all(type == "string"))] | all' "$FEATURE_DIR/config/skills.json"
  [ "$status" -eq 0 ]
}

@test "configure-skills.sh installs only the listed skills" {
  run run_script
  [ "$status" -eq 0 ]
  run grep 'agent-sop' "$NPX_LOG"
  [[ "$output" == *"--skill codebase-summary --skill code-task-generator"* ]]
  [[ "$output" != *"--skill *"* ]]
}

@test "configure-skills.sh skips a package once all its listed skills are installed" {
  echo '[{"name":"codebase-summary","source":"strands-agents/agent-sop"},{"name":"code-task-generator","source":"strands-agents/agent-sop"}]' >"$LIST_JSON"
  run run_script
  [ "$status" -eq 0 ]
  run grep -c 'add .*agent-sop' "$NPX_LOG"
  [ "$output" = 0 ]
}

@test "configure-skills.sh installs a listed skill that is still missing" {
  echo '[{"name":"codebase-summary","source":"strands-agents/agent-sop"}]' >"$LIST_JSON"
  run run_script
  [ "$status" -eq 0 ]
  run grep -c 'add .*agent-sop' "$NPX_LOG"
  [ "$output" = 1 ]
}
