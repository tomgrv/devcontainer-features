#!/usr/bin/env bats
# Persona (subagent) naming: one lowercase role noun per file, the name field matching the file name.

FEATURE_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"

@test "every subagent has a name matching its file and a real description" {
    for f in "$FEATURE_DIR"/stubs/.claude/agents/*.md "$FEATURE_DIR"/seeds-*/.claude/agents/*.md; do
        [ "$(sed -n 's/^name: //p' "$f" | head -n 1)" = "$(basename "$f" .md)" ]
        grep -q '^description: .\{20,\}' "$f"
    done
}

@test "the renamed evaluator leaves no old name behind and the old stub is retired" {
    ! grep -rq "harness-evaluator" "$FEATURE_DIR" --exclude-dir=tests --exclude=.clean --exclude=README.md
    grep -q '^DEL .claude/agents/harness-evaluator.md$' "$FEATURE_DIR/stubs/.clean"
}

@test "reviewer and releaser ship as personas of their own" {
    [ -f "$FEATURE_DIR/seeds-reviewer/.claude/agents/reviewer.md" ]
    [ -f "$FEATURE_DIR/seeds-releaser/.claude/agents/releaser.md" ]
}

@test "devcontainer-feature.json is valid JSON" {
    jq empty "$FEATURE_DIR/devcontainer-feature.json"
}

@test "every subagent declares a model tier" {
    for f in "$FEATURE_DIR"/stubs/.claude/agents/*.md "$FEATURE_DIR"/seeds-*/.claude/agents/*.md; do
        sed -n 's/^model: //p' "$f" | grep -qx 'opus\|sonnet\|haiku'
    done
}

@test "the team instruction lists every persona agent" {
    for f in "$FEATURE_DIR"/stubs/.claude/agents/*.md "$FEATURE_DIR"/seeds-*/.claude/agents/*.md; do
        grep -q "\`$(basename "$f" .md)\`" "$FEATURE_DIR/stubs/.agents/instructions/team.instructions.md"
    done
}

@test "reviewer ships a workflow that runs on ready PRs, evaluator is the release gate" {
    w="$FEATURE_DIR/seeds-reviewer/.github/workflows/review-pr.yml"
    grep -q 'ready_for_review' "$w"
    grep -q 'reviewer.md' "$w"
    ! grep -q 'evaluator' "$w"
}

@test "the releaser gates promotion on the evaluator" {
    grep -q 'evaluator' "$FEATURE_DIR/seeds-releaser/.claude/agents/releaser.md"
    grep -qi 'release gate' "$FEATURE_DIR/stubs/.claude/agents/evaluator.md"
}
