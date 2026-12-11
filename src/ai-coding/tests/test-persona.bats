#!/usr/bin/env bats
# Covers the persona option end to end: install.sh passes it to feature-install -v, feature-configure
# deploys seeds/ + seeds-<persona>/ (copy-if-absent), configure-persona.sh records the persona in the manifest.
# Needs the zz-* suite, feature-install/feature-configure with variant support (tomgrv/scripts) and mikefarah yq.

FEATURE_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"

setup() {
    command -v feature-install >/dev/null && feature-install -h 2>&1 | grep -q variant || skip "feature-install without variant support"
    TEST_DIR=$(mktemp -d)
    ORIG_DIR="$PWD"
    SRC="$TEST_DIR/src" # the feature as devcontainers unpacks it, minus stubs and the skills script
    TARGET="$TEST_DIR/share" # stands in for /usr/local/share/ai-coding
    mkdir -p "$SRC" "$TEST_DIR/repo"
    cp -a "$FEATURE_DIR"/seeds "$FEATURE_DIR"/seeds-* "$FEATURE_DIR"/configure-persona.sh "$SRC/"
    unset PERSONA
    cd "$TEST_DIR/repo"
    git init -q
    git config user.email t@t && git config user.name t
    mkdir .governance
    cp "$FEATURE_DIR/stubs/.governance/agent-context.yaml" .governance/
}

teardown() {
    cd "$ORIG_DIR"
    rm -rf "$TEST_DIR"
}

# install <type> then configure, as devcontainer build and postCreate do
deploy() {
    feature-install -s "$SRC" -t "$TARGET" -v "$1" "$SRC/install.sh" >/dev/null &&
        feature-configure -s "$TARGET" ai-coding >/dev/null
}

@test "install.sh passes the persona (default engineer) to feature-install" {
    grep -q 'feature-install -v "${PERSONA:-engineer}"' "$FEATURE_DIR/install.sh"
}

@test "engineer seeds agent docs and agent, not hub files" {
    run deploy engineer
    [ "$status" -eq 0 ]
    for f in agent/mandate.md agent/roadmap.md agent/kpis.md agent/learnings.md .claude/agents/engineer.md .agents/instructions/persona-engineer.instructions.md; do
        [ -f "$f" ]
    done
    [ ! -e .governance/registry.yaml ] && [ ! -e .claude/agents/chief-of-staff.md ]
    [ "$(yq .persona .governance/agent-context.yaml)" = engineer ]
}

@test "chief-of-staff seeds registry, priorities and chief of staff, listed in the manifest" {
    run deploy chief-of-staff
    [ "$status" -eq 0 ]
    for f in .governance/registry.yaml .governance/priorities.md .claude/agents/chief-of-staff.md agent/learnings.md; do
        [ -f "$f" ]
    done
    [ ! -e .claude/agents/engineer.md ]
    [ "$(yq .persona .governance/agent-context.yaml)" = chief-of-staff ]
    run yq '.documents[] | select(.path == ".governance/registry.yaml") | .status' .governance/agent-context.yaml
    [ "$output" = missing ]
    # the registry is valid YAML with no invented repositories
    [ "$(yq '.repositories | length' .governance/registry.yaml)" = 0 ]
}

@test "unknown persona fails at install without touching the repo" {
    run feature-install -s "$SRC" -t "$TARGET" -v nope "$SRC/install.sh"
    [ "$status" -ne 0 ]
    [ ! -e agent ]
}

@test "idempotent: never overwrites edits or review fields, no duplicate manifest entries" {
    deploy engineer
    echo "# mine" >>agent/mandate.md
    yq -i '(.documents[] | select(.path == "agent/learnings.md") | .last_reviewed) = "2026-12-01"' .governance/agent-context.yaml
    run feature-configure -s "$TARGET" ai-coding
    [ "$status" -eq 0 ]
    grep -q '^# mine' agent/mandate.md
    [ "$(yq '[.documents[] | select(.path == "agent/learnings.md")] | length' .governance/agent-context.yaml)" = 1 ]
    [ "$(yq '.documents[] | select(.path == "agent/learnings.md") | .last_reviewed' .governance/agent-context.yaml)" = 2026-12-01 ]
}

@test "startup hook prints the persona" {
    deploy engineer
    mkdir -p .claude/hooks
    cp "$FEATURE_DIR"/stubs/.claude/hooks/harness-startup.sh .claude/hooks/
    echo x >seed && git add seed && git commit -qm seed
    run sh .claude/hooks/harness-startup.sh
    [[ "$output" == *"Persona: engineer"* ]]
}

@test "personas combine: engineer plus reviewer seeds both agents" {
    run deploy engineer,reviewer
    [ "$status" -eq 0 ]
    [ -f .claude/agents/engineer.md ] && [ -f .claude/agents/reviewer.md ]
    [ ! -e .claude/agents/releaser.md ]
    [ "$(yq .persona .governance/agent-context.yaml)" = engineer,reviewer ]
}

@test "a repo can hold chief-of-staff and engineer together without file collisions" {
    run deploy chief-of-staff,engineer
    [ "$status" -eq 0 ]
    for f in .governance/mandate.md agent/mandate.md .governance/registry.yaml .claude/agents/chief-of-staff.md .claude/agents/engineer.md .agents/instructions/persona-chief-of-staff.instructions.md .agents/instructions/persona-engineer.instructions.md; do
        [ -f "$f" ]
    done
    [ "$(yq .persona .governance/agent-context.yaml)" = chief-of-staff,engineer ]
}

@test "option is declared as persona with an engineer default" {
    run jq -r '.options.persona.default' "$FEATURE_DIR/devcontainer-feature.json"
    [ "$status" -eq 0 ]
    [ "$output" = engineer ]
}
