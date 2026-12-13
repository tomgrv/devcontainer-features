#!/usr/bin/env bats
# Installs common-utils then this feature in a throwaway devcontainer base
# image (as the devcontainer build would) and checks act and the act-*
# helpers land on PATH. act is not run against a workflow: that needs
# docker-in-docker (dependsOn).
# Needs docker and access to github.com releases; FEATURE_TEST_IMAGE
# overrides the base image.

SRC_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/../.." && pwd)"

setup_file() {
    command -v docker >/dev/null 2>&1 || skip "docker not available"
    docker info >/dev/null 2>&1 || skip "docker daemon not reachable"
    export CTR="act-feature-test-$$"
    docker run -d --name "$CTR" -v "$SRC_DIR:/features:ro" \
        "${FEATURE_TEST_IMAGE:-mcr.microsoft.com/devcontainers/base:ubuntu}" sleep infinity >/dev/null
    # VERSION is the feature option's default; dependsOn common-utils, which
    # puts feature-install/feature-configure on PATH
    docker exec -e VERSION=master "$CTR" sh -c 'sh /features/common-utils/install.sh && sh /features/act/install.sh' \
        >"$BATS_FILE_TMPDIR/install.log" 2>&1 &&
        echo 0 >"$BATS_FILE_TMPDIR/status" || echo $? >"$BATS_FILE_TMPDIR/status"
}

teardown_file() {
    [ -n "${CTR:-}" ] && docker rm -f "$CTR" >/dev/null 2>&1 || true
}

in_ctr() {
    docker exec -w /tmp "$CTR" bash -c "$1"
}

@test "install.sh: completes on a devcontainer base image" {
    [ "$(cat "$BATS_FILE_TMPDIR/status")" -eq 0 ] || {
        tail -40 "$BATS_FILE_TMPDIR/install.log"
        false
    }
}

# feature-install logs a failed install-*.sh but still exits 0, so this check
# (not the one above) is what catches a failed act download.
@test "install.sh: installs a working act binary" {
    run in_ctr 'act --version'
    [ "$status" -eq 0 ]
    [[ "$output" == "act version "* ]]
}

@test "install.sh: puts act-run and act-reset on PATH" {
    run in_ctr 'test -x "$(command -v act-run)" && test -x "$(command -v act-reset)"'
    [ "$status" -eq 0 ]
}
