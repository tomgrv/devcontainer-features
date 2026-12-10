#!/usr/bin/env bats
# Covers install-repotype.sh and configure-repotype.sh: the repoType option is
# persisted at install, then configure seeds the harness/functional structure
# (copy-if-absent) and records the type in the context manifest.
# Needs the zz-* suite (zz-args, zz-colors) and mikefarah's yq on PATH; zz-log and zz-context are shimmed.

FEATURE_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"

setup() {
    TEST_DIR=$(mktemp -d)
    ORIG_DIR="$PWD"
    SRC="$TEST_DIR/share" # stands in for /usr/local/share/ai-coding
    command -v zz-args >/dev/null || skip "zz-args not installed"
    mkdir -p "$SRC" "$TEST_DIR/bin" "$TEST_DIR/repo"
    ln -s "$FEATURE_DIR/../common-utils/bin/feature-variant.sh" "$TEST_DIR/bin/feature-variant"
    cp -a "$FEATURE_DIR"/seeds "$FEATURE_DIR"/seeds-* "$SRC/"
    cat >"$TEST_DIR/bin/zz-log" <<'SH'
#!/bin/sh
shift
echo "$*" >&2
SH
    printf '#!/bin/sh\necho source=%s\necho target=%s\n' "$SRC" "$SRC" >"$TEST_DIR/bin/zz-context"
    chmod +x "$TEST_DIR/bin/"*
    export PATH="$TEST_DIR/bin:$PATH" source="$SRC"
    unset REPOTYPE
    cd "$TEST_DIR/repo"
    git init -q
    mkdir .governance
    cp "$FEATURE_DIR/stubs/.governance/agent-context.yaml" .governance/
}

teardown() {
    cd "$ORIG_DIR"
    rm -rf "$TEST_DIR"
}

@test "install: persists the option, defaults to functional" {
    run sh "$FEATURE_DIR/install-repotype.sh"
    [ "$status" -eq 0 ]
    [ "$(cat "$SRC/repo-type")" = functional ]
    REPOTYPE=harness run sh "$FEATURE_DIR/install-repotype.sh"
    [ "$(cat "$SRC/repo-type")" = harness ]
}

@test "install: rejects an unknown type" {
    REPOTYPE=nope run sh "$FEATURE_DIR/install-repotype.sh"
    [ "$status" -ne 0 ]
    [ ! -e "$SRC/repo-type" ]
}

@test "configure: functional seeds agent docs and agent, not hub files" {
    run sh "$FEATURE_DIR/configure-repotype.sh"
    [ "$status" -eq 0 ]
    for f in agent/mandate.md agent/roadmap.md agent/kpis.md agent/learnings.md .claude/agents/functional-agent.md .agents/instructions/repo-type.instructions.md; do
        [ -f "$f" ]
    done
    [ ! -e .governance/registry.yaml ] && [ ! -e .claude/agents/chief-of-staff.md ]
    [ "$(yq .repo_type .governance/agent-context.yaml)" = functional ]
}

@test "configure: harness seeds registry, priorities and chief of staff, listed in the manifest" {
    echo harness >"$SRC/repo-type"
    run sh "$FEATURE_DIR/configure-repotype.sh"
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

@test "configure: REPOTYPE wins over the persisted type" {
    echo functional >"$SRC/repo-type"
    REPOTYPE=harness run sh "$FEATURE_DIR/configure-repotype.sh"
    [ -f .governance/registry.yaml ]
}

@test "configure: idempotent, never overwrites edits or review fields, no duplicate manifest entries" {
    sh "$FEATURE_DIR/configure-repotype.sh"
    echo "# mine" >>agent/mandate.md
    yq -i '(.documents[] | select(.path == "agent/learnings.md") | .last_reviewed) = "2026-12-01"' .governance/agent-context.yaml
    run sh "$FEATURE_DIR/configure-repotype.sh"
    [ "$status" -eq 0 ]
    grep -q '^# mine' agent/mandate.md
    [ "$(yq '[.documents[] | select(.path == "agent/learnings.md")] | length' .governance/agent-context.yaml)" = 1 ]
    [ "$(yq '.documents[] | select(.path == "agent/learnings.md") | .last_reviewed' .governance/agent-context.yaml)" = 2026-12-01 ]
}

@test "configure: unknown type fails without touching the repo" {
    REPOTYPE=nope run sh "$FEATURE_DIR/configure-repotype.sh"
    [ "$status" -ne 0 ]
    [ ! -e agent ]
}

@test "startup hook prints the repo type" {
    sh "$FEATURE_DIR/configure-repotype.sh"
    mkdir -p .claude/hooks
    cp "$FEATURE_DIR"/stubs/.claude/hooks/harness-startup.sh .claude/hooks/
    git config user.email t@t && git config user.name t
    echo x >seed && git add seed && git commit -qm seed
    run sh .claude/hooks/harness-startup.sh
    [[ "$output" == *"Repository type: functional"* ]]
}

@test "option is declared with both values and a functional default" {
    run jq -r '.options.repoType | "\(.default) \(.enum | join(","))"' "$FEATURE_DIR/devcontainer-feature.json"
    [ "$output" = "functional functional,harness" ]
}
