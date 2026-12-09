#!/usr/bin/env bats
# Covers bin/feature-seed.sh: copy-if-absent deployment of seeds layers.
# Needs the zz-* suite (zz-args, zz-colors, zz-log) on PATH.

SCRIPT="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)/bin/feature-seed.sh"

setup() {
    command -v zz-args >/dev/null || skip "zz-args not installed"
    TEST_DIR=$(mktemp -d)
    ORIG_DIR="$PWD"
    SRC="$TEST_DIR/share/demo"
    mkdir -p "$SRC/seeds/a/dir" "$SRC/seeds/b" "$TEST_DIR/repo" "$TEST_DIR/target"
    echo a >"$SRC/seeds/a/dir/one.md"
    echo b >"$SRC/seeds/b/two.md"
    cd "$TEST_DIR/repo"
}

teardown() {
    cd "$ORIG_DIR"
    rm -rf "$TEST_DIR"
}

@test "seeds only the requested layers" {
    run sh "$SCRIPT" -s "$SRC" -l a demo
    [ "$status" -eq 0 ]
    [ -f dir/one.md ] && [ ! -e two.md ]
}

@test "no layer given seeds everything under seeds" {
    run sh "$SCRIPT" -s "$SRC" demo
    [ -f a/dir/one.md ] && [ -f b/two.md ]
}

@test "never overwrites an existing file" {
    echo mine >two.md
    run sh "$SCRIPT" -s "$SRC" -l b demo
    [ "$status" -eq 0 ]
    [ "$(cat two.md)" = mine ]
}

@test "unknown layer fails, missing seeds is a no-op" {
    run sh "$SCRIPT" -s "$SRC" -l nope demo
    [ "$status" -ne 0 ]
    run sh "$SCRIPT" -s "$TEST_DIR" demo
    [ "$status" -eq 0 ]
}

@test "usage without a feature name" {
    run sh "$SCRIPT"
    [ "$status" -ne 0 ]
}

@test "install mode copies seeds next to the installed stubs" {
    run sh "$SCRIPT" -i -s "$SRC" -t "$TEST_DIR/target" demo
    [ "$status" -eq 0 ]
    [ -f "$TEST_DIR/target/seeds/b/two.md" ]
}
