#!/usr/bin/env bats
# Every feature must ship tests: CI's run-workspace-tests only warns (and
# stays green) when a workspace has no "test" script, so a feature without
# one would silently go untested.

REPO_ROOT="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"

@test "every feature has a test script and a tests/ suite" {
    missing=""
    for pkg in "$REPO_ROOT"/src/*/package.json; do
        dir=$(dirname "$pkg")
        jq -e '.scripts.test | strings | length > 0' "$pkg" >/dev/null &&
            compgen -G "$dir/tests/*.bats" >/dev/null ||
            missing="$missing $(basename "$dir")"
    done
    [ -z "$missing" ] || {
        echo "features without a test script or tests/*.bats:$missing"
        false
    }
}
