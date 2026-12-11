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

@test "reviewer and releaser ship for every repo type" {
    [ -f "$FEATURE_DIR/stubs/.claude/agents/reviewer.md" ]
    [ -f "$FEATURE_DIR/stubs/.claude/agents/releaser.md" ]
}
