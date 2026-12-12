#!/usr/bin/env bats
# Covers the hub scripts: deterministic release survey, keyword routing, registry sync, capped dispatch.
# Needs the zz-* suite and mikefarah yq; gh is faked.

FEATURE_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"

setup() {
    command -v zz-args >/dev/null && yq --version 2>&1 | grep -q mikefarah || skip "zz-args or mikefarah yq missing"
    T=$(mktemp -d)
    mkdir "$T/bin"
    for f in "$FEATURE_DIR"/bin/*.sh; do ln -s "$f" "$T/bin/$(basename "$f" .sh)"; done
    PATH="$T/bin:$PATH"
    cd "$T"
    mkdir -p .governance
    cat >.governance/registry.yaml <<'YAML'
version: 1
repositories:
  - repo: acme/api
    personas: [engineer]
    keywords: [api, backend]
    status: active
  - repo: acme/web
    personas: [engineer]
    keywords: [frontend, ui]
    status: active
  - repo: acme/old
    keywords: [legacy]
    status: retired
YAML
}

teardown() {
    cd /
    rm -rf "$T"
}

classify() { printf '%s\n' "$1" | agent-survey-classify -c "${2:-success}" -b "${3:-0}"; }

@test "classify: feat and fix with green CI is READY" {
    run classify $'feat(x): add thing\nfix: repair'
    [ "$output" = READY ]
}

@test "classify: each rule waits with its own reason" {
    run classify $'feat: a\nupdate stuff'
    [[ "$output" == "WAIT: a commit is not Conventional"* ]]
    run classify $'feat: a\nfix: wip tweak'
    [[ "$output" == "WAIT: wip"* ]]
    run classify $'docs: a\nchore: b'
    [[ "$output" == "WAIT: only docs"* ]]
    run classify $'feat: a\nrevert: feat a'
    [[ "$output" == "WAIT: revert"* ]]
    run classify 'feat: a' failure
    [[ "$output" == "WAIT: CI on develop is failure" ]]
    run classify 'feat: a' success 2
    [[ "$output" == "WAIT: 2 open blocker"* ]]
    run classify ''
    [[ "$output" == "WAIT: no unreleased"* ]]
}

@test "route: one keyword match returns the repo, none or several escalate" {
    run agent-route "fix the backend api timeout"
    [ "$status" -eq 0 ] && [ "$output" = acme/api ]
    run agent-route "legacy cleanup"
    [ "$status" -eq 2 ]
    run agent-route "api and frontend work"
    [ "$status" -eq 2 ]
    [[ "$output" == *acme/api* && "$output" == *acme/web* ]]
}

@test "registry-sync copies personas from the repo manifest and leaves others alone" {
    cat >"$T/bin/gh" <<'GH'
#!/bin/sh
case "$*" in
*acme/api*) printf 'persona: engineer,reviewer\n' | base64 ;;
*) exit 1 ;;
esac
GH
    chmod +x "$T/bin/gh"
    run agent-registry-sync
    [ "$status" -eq 0 ]
    [ "$(yq '.repositories[] | select(.repo == "acme/api") | .personas | join(",")' .governance/registry.yaml)" = engineer,reviewer ]
    [ "$(yq '.repositories[] | select(.repo == "acme/api") | .last_synced' .governance/registry.yaml)" != null ]
    [ "$(yq '.repositories[] | select(.repo == "acme/web") | .last_synced' .governance/registry.yaml)" = null ]
}

@test "dispatch: opens one issue, logs it, and stops at the attempt cap" {
    cat >"$T/bin/gh" <<'GH'
#!/bin/sh
case "$1 $2" in
"issue list") echo "${FAKE_ATTEMPTS:-0}" ;;
"issue create") echo "https://github.com/acme/api/issues/9" ;;
esac
GH
    chmod +x "$T/bin/gh"
    echo "do it" >body.md
    run agent-dispatch -r acme/api -p engineer -t "Do it" -b body.md -k task-1
    [ "$status" -eq 0 ]
    [ "$output" = "https://github.com/acme/api/issues/9" ]
    [ "$(jq -r .attempt .agents/usage.jsonl)" = 1 ]
    FAKE_ATTEMPTS=3 run agent-dispatch -r acme/api -t "Do it" -b body.md -k task-1
    [ "$status" -eq 3 ]
    [ "$(wc -l <.agents/usage.jsonl | tr -d ' ')" = 1 ]
    run agent-usage
    [[ "$output" == *"| engineer | 1 | 1 |"* ]]
}

@test "gitlab: dispatch counts attempts and creates the issue through glab" {
    cat >"$T/bin/glab" <<'GL'
#!/bin/sh
case "$*" in
*"-X POST"*) echo '{"web_url":"https://gitlab.com/acme/api/-/issues/4"}' ;;
*issues*search*) echo "${FAKE_ATTEMPTS:-0}" | sed 's/^/[/;s/$/]/' | sed 's/\[0\]/[]/;s/\[3\]/[1,2,3]/' ;;
esac
GL
    chmod +x "$T/bin/glab"
    echo "do it" >body.md
    AGENT_FORGE=gitlab run agent-dispatch -r acme/api -t "Do it" -b body.md -k task-2
    [ "$status" -eq 0 ]
    [ "$output" = "https://gitlab.com/acme/api/-/issues/4" ]
    AGENT_FORGE=gitlab FAKE_ATTEMPTS=3 run agent-dispatch -r acme/api -t "Do it" -b body.md -k task-2
    [ "$status" -eq 3 ]
}

@test "gitlab: ci state maps pipeline status" {
    cat >"$T/bin/glab" <<'GL'
#!/bin/sh
echo '[{"status":"failed"}]'
GL
    chmod +x "$T/bin/glab"
    AGENT_FORGE=gitlab run agent-forge-ci acme/api
    [ "$output" = failure ]
}
