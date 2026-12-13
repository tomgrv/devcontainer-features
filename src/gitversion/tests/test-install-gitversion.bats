#!/usr/bin/env bats
# Installs common-utils then this feature in a throwaway devcontainer base
# image (as the devcontainer build would) and checks the gitversion wrapper
# and the gv/bump-* scripts land on PATH. GitVersion itself (docker image or
# dotnet tool, fetched by configure-gitversion.sh) is not pulled or run here.
# Needs docker; FEATURE_TEST_IMAGE overrides the base image.

SRC_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/../.." && pwd)"

setup_file() {
    command -v docker >/dev/null 2>&1 || skip "docker not available"
    docker info >/dev/null 2>&1 || skip "docker daemon not reachable"
    export CTR="gitversion-feature-test-$$"
    docker run -d --name "$CTR" -v "$SRC_DIR:/features:ro" \
        "${FEATURE_TEST_IMAGE:-mcr.microsoft.com/devcontainers/base:ubuntu}" sleep infinity >/dev/null
    # dependsOn common-utils, which puts feature-install/feature-configure on PATH
    docker exec -e VERSION=6.5.1 "$CTR" sh -c 'sh /features/common-utils/install.sh && sh /features/gitversion/install.sh' \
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

@test "install.sh: links gitversion to the wrapper, pinned to the requested version" {
    run in_ctr 'readlink -f "$(command -v gitversion)"'
    [ "$output" = "/usr/local/bin/docker-gitversion" ]
    run in_ctr 'grep -q "gittools/gitversion:6.5.1" /usr/local/bin/docker-gitversion'
    [ "$status" -eq 0 ]
}

@test "install.sh: puts gv and the bump-* scripts on PATH" {
    run in_ctr 'for c in gv bump-tag bump-version bump-changelog; do test -x "$(command -v $c)" || { echo "$c missing"; exit 1; }; done'
    [ "$status" -eq 0 ]
}
