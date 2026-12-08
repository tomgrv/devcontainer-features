#!/usr/bin/env bats
# secret.sh wraps the command in `sops exec-env .env.sops` and must keep arguments intact.

setup() {
    TEST_DIR=$(mktemp -d)
    cd "$TEST_DIR"
    git init -q
    touch .env.sops
    # fake sops: `sops exec-env <file> <cmd>` just runs <cmd>; fake zz-log is silent
    printf '#!/bin/sh\nshift; shift; exec sh -c "$1"\n' >sops
    printf '#!/bin/sh\n:\n' >zz-log
    chmod +x sops zz-log
}

teardown() { rm -rf "$TEST_DIR"; }

@test "secret: arguments with quotes, spaces and \$ survive sops exec-env" {
    ZZ_SECRET= PATH="$TEST_DIR:$PATH" run sh "${BATS_TEST_DIRNAME}/../bin/secret.sh" printf '%s|' "a'b" 'c $HOME'
    [ "$status" -eq 0 ]
    [ "$output" = "a'b|c \$HOME|" ]
}
