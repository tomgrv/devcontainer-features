#!/usr/bin/env bats
# Installs common-utils then this feature in a throwaway devcontainer base
# image (as the devcontainer build would) and checks the mkb* helpers land
# on PATH. minikube, kubectl and helm come from the upstream
# kubectl-helm-minikube feature (dependsOn) and are not installed or run
# here: a cluster needs docker-in-docker.
# Needs docker; FEATURE_TEST_IMAGE overrides the base image.

SRC_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/../.." && pwd)"

setup_file() {
    command -v docker >/dev/null 2>&1 || skip "docker not available"
    docker info >/dev/null 2>&1 || skip "docker daemon not reachable"
    export CTR="minikube-feature-test-$$"
    docker run -d --name "$CTR" -v "$SRC_DIR:/features:ro" \
        "${FEATURE_TEST_IMAGE:-mcr.microsoft.com/devcontainers/base:ubuntu}" sleep infinity >/dev/null
    # dependsOn common-utils, which puts feature-install/feature-configure on PATH
    docker exec "$CTR" sh -c 'sh /features/common-utils/install.sh && sh /features/minikube/install.sh' \
        >"$BATS_FILE_TMPDIR/install.log" 2>&1 &&
        echo 0 >"$BATS_FILE_TMPDIR/status" || echo $? >"$BATS_FILE_TMPDIR/status"
}

teardown_file() {
    [ -n "${CTR:-}" ] && docker rm -f "$CTR" >/dev/null 2>&1 || true
}

@test "install.sh: completes on a devcontainer base image" {
    [ "$(cat "$BATS_FILE_TMPDIR/status")" -eq 0 ] || {
        tail -40 "$BATS_FILE_TMPDIR/install.log"
        false
    }
}

@test "install.sh: puts every bin/ script on PATH as an executable command" {
    for script in "$SRC_DIR"/minikube/bin/*.sh; do
        name=$(basename "$script" .sh)
        run docker exec "$CTR" bash -c "test -x \"\$(command -v $name)\""
        [ "$status" -eq 0 ] || {
            echo "$name not on PATH"
            false
        }
    done
}
