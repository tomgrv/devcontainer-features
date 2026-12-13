#!/usr/bin/env bats
# Installs common-utils then this feature in a throwaway devcontainer base
# image (as the devcontainer build would), then runs its postStartCommand
# (feature-configure scripting) in a fresh git repo.
# Needs docker; FEATURE_TEST_IMAGE overrides the base image.

SRC_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/../.." && pwd)"

setup_file() {
    command -v docker >/dev/null 2>&1 || skip "docker not available"
    docker info >/dev/null 2>&1 || skip "docker daemon not reachable"
    export CTR="scripting-feature-test-$$"
    docker run -d --name "$CTR" -v "$SRC_DIR:/features:ro" \
        "${FEATURE_TEST_IMAGE:-mcr.microsoft.com/devcontainers/base:ubuntu}" sleep infinity >/dev/null
    # dependsOn common-utils, which puts feature-install/feature-configure on PATH
    docker exec "$CTR" sh -c 'sh /features/common-utils/install.sh && sh /features/scripting/install.sh' \
        >"$BATS_FILE_TMPDIR/install.log" 2>&1 &&
        echo 0 >"$BATS_FILE_TMPDIR/status" || echo $? >"$BATS_FILE_TMPDIR/status"
}

teardown_file() {
    [ -n "${CTR:-}" ] && docker rm -f "$CTR" >/dev/null 2>&1 || true
}

in_repo() {
    docker exec -w /tmp/repo "$CTR" bash -c "$1"
}

@test "install.sh: completes on a devcontainer base image" {
    [ "$(cat "$BATS_FILE_TMPDIR/status")" -eq 0 ] || {
        tail -40 "$BATS_FILE_TMPDIR/install.log"
        false
    }
}

@test "feature-configure scripting: deploys the standard setup.sh into a repo" {
    docker exec "$CTR" sh -c 'mkdir -p /tmp/repo && git -C /tmp/repo init -q'
    run in_repo 'feature-configure scripting'
    [ "$status" -eq 0 ]
    run in_repo 'test -x setup.sh && cmp setup.sh /features/scripting/stubs/setup.sh'
    [ "$status" -eq 0 ]
}

@test "feature-configure scripting: restores a drifted setup.sh" {
    in_repo 'echo drifted >setup.sh'
    run in_repo 'feature-configure scripting'
    [ "$status" -eq 0 ]
    run in_repo 'cmp setup.sh /features/scripting/stubs/setup.sh'
    [ "$status" -eq 0 ]
}
