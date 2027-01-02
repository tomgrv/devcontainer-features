#!/usr/bin/env bats
# A merge driver that fails must still leave both sides in the file: git keeps
# "ours" untouched otherwise, and committing it would drop "theirs".

setup() {
    SCRIPT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)/configure-mergedrivers.sh"
    BIN=$(mktemp -d)
    WORK=$(mktemp -d)
    printf '#!/bin/sh\nexit 1\n' >"$BIN/json-merge"
    printf '#!/bin/sh\n:\n' >"$BIN/zz-log"
    chmod +x "$BIN/json-merge" "$BIN/zz-log"
    export PATH="$BIN:$PATH"
    cd "$WORK"
    git init -q -b main .
    git config user.name t && git config user.email t@t && git config commit.gpgsign false
}

teardown() {
    rm -rf "$BIN" "$WORK"
}

@test "merge drivers: a failing tool falls back to git's text merge with markers" {
    sh "$SCRIPT"
    echo '*.json merge=json' >.gitattributes
    echo '{"a":1}' >f.json
    git add . && git commit -qm base
    git checkout -qb other && echo '{"a":2}' >f.json && git commit -qam theirs
    git checkout -q main && echo '{"a":3}' >f.json && git commit -qam ours

    run git merge --no-edit other
    [ "$status" -ne 0 ]
    grep -q '^<<<<<<<' f.json
    grep -q '"a":2' f.json
}
