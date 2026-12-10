#!/usr/bin/env bats
# Covers the repoType option end to end: install.sh passes it to feature-install -v, feature-configure
# deploys seeds/ + seeds-<type>/ (copy-if-absent), configure-repotype.sh records the type in the manifest.
# Needs the zz-* suite, feature-install/feature-configure with variant support (tomgrv/scripts) and mikefarah yq.

FEATURE_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"

setup() {
    command -v feature-install >/dev/null && feature-install -h 2>&1 | grep -q variant || skip "feature-install without variant support"
    TEST_DIR=$(mktemp -d)
    ORIG_DIR="$PWD"
    SRC="$TEST_DIR/src" # the feature as devcontainers unpacks it, minus stubs and the skills script
    TARGET="$TEST_DIR/share" # stands in for /usr/local/share/ai-coding
    mkdir -p "$SRC" "$TEST_DIR/repo"
    cp -a "$FEATURE_DIR"/seeds "$FEATURE_DIR"/seeds-* "$FEATURE_DIR"/configure-repotype.sh "$SRC/"
    unset REPOTYPE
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

@test "install.sh passes repoType (default functional) to feature-install" {
    grep -q 'feature-install -v "${REPOTYPE:-functional}"' "$FEATURE_DIR/install.sh"
}

@test "functional seeds agent docs and agent, not hub files" {
    run deploy functional
    [ "$status" -eq 0 ]
    for f in agent/mandate.md agent/roadmap.md agent/kpis.md agent/learnings.md .claude/agents/functional-agent.md .agents/instructions/repo-type.instructions.md; do
        [ -f "$f" ]
    done
    [ ! -e .governance/registry.yaml ] && [ ! -e .claude/agents/chief-of-staff.md ]
    [ "$(yq .repo_type .governance/agent-context.yaml)" = functional ]
}

@test "harness seeds registry, priorities and chief of staff, listed in the manifest" {
    run deploy harness
    [ "$status" -eq 0 ]
    for f in .governance/registry.yaml .governance/priorities.md .claude/agents/chief-of-staff.md agent/learnings.md; do
        [ -f "$f" ]
    done
    [ ! -e .claude/agents/functional-agent.md ]
    [ "$(yq .repo_type .governance/agent-context.yaml)" = harness ]
    run yq '.documents[] | select(.path == ".governance/registry.yaml") | .status' .governance/agent-context.yaml
    [ "$output" = missing ]
    # the registry is valid YAML with no invented agents
    [ "$(yq '.agents | length' .governance/registry.yaml)" = 0 ]
}

@test "unknown type fails at install without touching the repo" {
    run feature-install -s "$SRC" -t "$TARGET" -v nope "$SRC/install.sh"
    [ "$status" -ne 0 ]
    [ ! -e agent ]
}

@test "idempotent: never overwrites edits or review fields, no duplicate manifest entries" {
    deploy functional
    echo "# mine" >>agent/mandate.md
    yq -i '(.documents[] | select(.path == "agent/learnings.md") | .last_reviewed) = "2026-12-01"' .governance/agent-context.yaml
    run feature-configure -s "$TARGET" ai-coding
    [ "$status" -eq 0 ]
    grep -q '^# mine' agent/mandate.md
    [ "$(yq '[.documents[] | select(.path == "agent/learnings.md")] | length' .governance/agent-context.yaml)" = 1 ]
    [ "$(yq '.documents[] | select(.path == "agent/learnings.md") | .last_reviewed' .governance/agent-context.yaml)" = 2026-12-01 ]
}

@test "startup hook prints the repo type" {
    deploy functional
    mkdir -p .claude/hooks
    cp "$FEATURE_DIR"/stubs/.claude/hooks/harness-startup.sh .claude/hooks/
    echo x >seed && git add seed && git commit -qm seed
    run sh .claude/hooks/harness-startup.sh
    [[ "$output" == *"Repository type: functional"* ]]
}

@test "option is declared with both values and a functional default" {
    run jq -r '.options.repoType | "\(.default) \(.enum | join(","))"' "$FEATURE_DIR/devcontainer-feature.json"
    [ "$output" = "functional functional,harness" ]
}
