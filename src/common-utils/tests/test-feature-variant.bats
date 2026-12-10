#!/usr/bin/env bats
# Covers bin/feature-variant.sh: default seeds/, variant seeds-<v>/ and stubs-<v>/, install mode.
# Needs the zz-* suite (zz-args, zz-colors, zz-log) on PATH; the stubs-<v> test also needs feature-configure.

SCRIPT="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)/bin/feature-variant.sh"

setup() {
    command -v zz-args >/dev/null || skip "zz-args not installed"
    TEST_DIR=$(mktemp -d)
    ORIG_DIR="$PWD"
    SRC="$TEST_DIR/share/demo"
    mkdir -p "$SRC/seeds" "$SRC/seeds-a/dir" "$SRC/seeds-b" "$SRC/stubs-a" "$TEST_DIR/repo" "$TEST_DIR/target"
    echo d >"$SRC/seeds/default.md"
    echo a >"$SRC/seeds-a/dir/one.md"
    echo b >"$SRC/seeds-b/two.md"
    echo s >"$SRC/stubs-a/stub.txt"
    cd "$TEST_DIR/repo"
    git init -q
}

teardown() {
    cd "$ORIG_DIR"
    rm -rf "$TEST_DIR"
}

@test "default seeds always, variant seeds only for the requested variant" {
    run sh "$SCRIPT" -s "$SRC" -v a demo
    [ "$status" -eq 0 ]
    [ -f default.md ] && [ -f dir/one.md ] && [ ! -e two.md ]
}

@test "no variant deploys the defaults only" {
    run sh "$SCRIPT" -s "$SRC" demo
    [ "$status" -eq 0 ]
    [ -f default.md ] && [ ! -e dir/one.md ]
}

@test "never overwrites an existing file" {
    echo mine >two.md
    run sh "$SCRIPT" -s "$SRC" -v b demo
    [ "$status" -eq 0 ]
    [ "$(cat two.md)" = mine ]
}

@test "stubs-<variant> is deployed through feature-configure" {
    command -v feature-configure >/dev/null || skip "feature-configure not installed"
    run sh "$SCRIPT" -s "$SRC" -v a demo
    [ "$status" -eq 0 ]
    [ -f stub.txt ]
}

@test "unknown variant fails, missing seeds is a no-op" {
    run sh "$SCRIPT" -s "$SRC" -v nope demo
    [ "$status" -ne 0 ]
    run sh "$SCRIPT" -s "$TEST_DIR" demo
    [ "$status" -eq 0 ]
}

@test "usage without a feature name" {
    run sh "$SCRIPT"
    [ "$status" -ne 0 ]
}

@test "install mode copies seeds and variant folders next to the installed stubs" {
    run sh "$SCRIPT" -i -s "$SRC" -t "$TEST_DIR/target" demo
    [ "$status" -eq 0 ]
    [ -f "$TEST_DIR/target/seeds/default.md" ] && [ -f "$TEST_DIR/target/seeds-b/two.md" ] && [ -f "$TEST_DIR/target/stubs-a/stub.txt" ]
}
