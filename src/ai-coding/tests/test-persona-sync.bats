#!/usr/bin/env bats
# Covers persona-sync: one source (.claude/agents) generates the Copilot agents and the AGENTS.md index,
# -c reports drift, a second run changes nothing.

FEATURE_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"

setup() {
    command -v zz-args >/dev/null || skip "zz-args missing"
    T=$(mktemp -d)
    mkdir "$T/bin"
    ln -s "$FEATURE_DIR/bin/persona-sync.sh" "$T/bin/persona-sync"
    PATH="$T/bin:$PATH"
    mkdir "$T/repo" && cd "$T/repo"
    git init -q
    mkdir -p .claude/agents
    cp "$FEATURE_DIR"/stubs/.claude/agents/evaluator.md "$FEATURE_DIR"/seeds-reviewer/.claude/agents/reviewer.md "$FEATURE_DIR"/seeds-engineer/.claude/agents/engineer.md .claude/agents/
}

teardown() {
    cd /
    rm -rf "$T"
}

@test "generates a Copilot agent per persona with mapped tools and the same body" {
    run persona-sync
    [ "$status" -eq 0 ]
    for n in evaluator reviewer engineer; do [ -f ".github/agents/$n.agent.md" ]; done
    grep -q '^tools: \[read, search, execute\]$' .github/agents/reviewer.agent.md
    grep -q '^tools: \[read, search, execute, edit\]$' .github/agents/engineer.agent.md
    grep -q 'You review the PR statically' .github/agents/reviewer.agent.md
    ! grep -q '^model:' .github/agents/reviewer.agent.md
}

@test "writes the persona index into AGENTS.md and keeps the rest of the file" {
    printf '# Mine\n\nKeep this.\n' >AGENTS.md
    run persona-sync
    grep -q 'Keep this.' AGENTS.md
    grep -q '^- `reviewer`: ' AGENTS.md
    [ "$(grep -c 'persona-sync:start' AGENTS.md)" = 1 ]
}

@test "idempotent, and -c reports drift only when a source changed" {
    persona-sync
    run persona-sync -c
    [ "$status" -eq 0 ]
    sed -i 's/^description: Code reviewer/description: Careful code reviewer/' .claude/agents/reviewer.md
    run persona-sync -c
    [ "$status" -eq 1 ]
    persona-sync
    run persona-sync -c
    [ "$status" -eq 0 ]
    grep -q 'Careful code reviewer' AGENTS.md
}

@test "this repo's dogfooded persona files equal the feature's and are in sync with the generated ones" {
    root="$(cd "$FEATURE_DIR/../.." && pwd)"
    for n in evaluator reviewer releaser; do
        src=$(ls "$FEATURE_DIR"/stubs/.claude/agents/$n.md "$FEATURE_DIR"/seeds-*/.claude/agents/$n.md 2>/dev/null | head -n 1)
        cmp -s "$src" "$root/.claude/agents/$n.md"
    done
    cd "$root"
    run persona-sync -c
    [ "$status" -eq 0 ]
}
