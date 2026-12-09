#!/usr/bin/env bats
# Covers configure-diffdrivers.sh registering the sops textconv diff driver.

FEATURE_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"

setup() {
    TEST_DIR=$(mktemp -d)
    ORIG_DIR="$PWD"
    cd "$TEST_DIR"
    git init -q
    mkdir -p bin
    printf '#!/bin/sh\nshift 0\n' >bin/zz-log
    chmod +x bin/zz-log
}

teardown() {
    cd "$ORIG_DIR"
    rm -rf "$TEST_DIR"
}

@test "configure-diffdrivers.sh: registers diff.sopsdiffer.textconv" {
    run env PATH="$TEST_DIR/bin:$PATH" sh "$FEATURE_DIR/configure-diffdrivers.sh"
    [ "$status" -eq 0 ]
    [[ "$(git config diff.sopsdiffer.textconv)" == "sops decrypt"* ]]
}

@test "stubs gitattributes: .env.sops uses the sopsdiffer diff driver" {
    grep -qx '.env.sops diff=sopsdiffer' "$FEATURE_DIR/stubs/..gitattributes"
}
