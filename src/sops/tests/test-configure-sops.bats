#!/usr/bin/env bats
# configure-sops.sh: one-time Doppler -> .env.sops migration, driven with fake doppler/sops/age tools.

setup() {
    TEST_DIR=$(mktemp -d)
    cd "$TEST_DIR"
    git init -q
    export HOME="$TEST_DIR/home" && mkdir -p "$HOME"
    printf '#!/bin/sh\n:\n' >zz-log
    printf '#!/bin/sh\nif [ "$1" = -y ]; then echo age1fake; else echo "# key" >"$2"; fi\n' >age-keygen
    printf '#!/bin/sh\necho "ENC:$(cat /dev/stdin)"\n' >sops
    printf '#!/bin/sh\n[ -n "$DOPPLER_FAIL" ] && exit 1\necho A=1\n' >doppler
    chmod +x zz-log age-keygen sops doppler
    export PATH="$TEST_DIR:$PATH"
}

teardown() { rm -rf "$TEST_DIR"; }

@test "migrates doppler secrets into .env.sops and writes .sops.yaml" {
    run sh "${BATS_TEST_DIRNAME}/../configure-sops.sh"
    [ "$status" -eq 0 ]
    [ "$(cat .env.sops)" = "ENC:A=1" ]
    grep -q age1fake .sops.yaml
    [ -f "$HOME/.config/sops/age/keys.txt" ]
}

@test "does nothing when .env.sops already exists" {
    echo keep >.env.sops
    run sh "${BATS_TEST_DIRNAME}/../configure-sops.sh"
    [ "$(cat .env.sops)" = "keep" ]
    [ ! -f .sops.yaml ]
}

@test "skips quietly when doppler is unavailable" {
    DOPPLER_FAIL=1 run sh "${BATS_TEST_DIRNAME}/../configure-sops.sh"
    [ "$status" -eq 0 ]
    [ ! -f .env.sops ]
}

@test "relies on the devcontainers-extra sops, age and age-keygen features, installing nothing" {
    run jq -r '.dependsOn | keys[]' "$BATS_TEST_DIRNAME/../devcontainer-feature.json"
    for f in sops age age-keygen; do [[ "$output" == *"devcontainers-extra/features/$f:1"* ]]; done
    [ ! -e "$BATS_TEST_DIRNAME/../install-sops.sh" ]
}
