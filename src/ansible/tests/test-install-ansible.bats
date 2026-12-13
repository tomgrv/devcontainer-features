#!/usr/bin/env bats
# Stands in for the dependsOn chain in a throwaway container (age + sops binaries as
# the devcontainers-extra features install them, Ansible through pipx),
# then runs install-ansible.sh and checks the toolchain it leaves behind.
# Needs docker; ANSIBLE_TEST_IMAGE overrides the Debian/Ubuntu base image.

SRC_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/../.." && pwd)"

setup_file() {
    command -v docker >/dev/null 2>&1 || skip "docker not available"
    docker info >/dev/null 2>&1 || skip "docker daemon not reachable"
    export CTR="ansible-feature-test-$$"
    docker run -d --name "$CTR" -v "$SRC_DIR:/features:ro" \
        "${ANSIBLE_TEST_IMAGE:-debian:bookworm-slim}" sleep infinity >/dev/null
    docker exec "$CTR" sh -c '
        apt-get update -y && apt-get install -y --no-install-recommends age curl ca-certificates &&
        curl -sSfL -o /usr/local/bin/sops "https://github.com/getsops/sops/releases/download/v3.9.4/sops-v3.9.4.linux.$(dpkg --print-architecture)" &&
        chmod +x /usr/local/bin/sops &&
        apt-get install -y --no-install-recommends pipx &&
        PIPX_HOME=/opt/pipx PIPX_BIN_DIR=/usr/local/bin pipx install --include-deps ansible &&
        sh /features/ansible/install-ansible.sh' >"$BATS_FILE_TMPDIR/install.log" 2>&1 &&
        echo 0 >"$BATS_FILE_TMPDIR/status" || echo $? >"$BATS_FILE_TMPDIR/status"
}

teardown_file() {
    [ -n "${CTR:-}" ] && docker rm -f "$CTR" >/dev/null 2>&1 || true
}

in_ctr() {
    docker exec -w /tmp "$CTR" sh -c "$1"
}

@test "install-ansible.sh: completes on top of its dependencies" {
    [ "$(cat "$BATS_FILE_TMPDIR/status")" -eq 0 ] || {
        tail -40 "$BATS_FILE_TMPDIR/install.log"
        false
    }
}

@test "install-ansible.sh: ansible, age and sops are on PATH" {
    run in_ctr 'ansible --version && ansible-playbook --version && age --version && age-keygen --version && sops --version'
    [ "$status" -eq 0 ]
}

@test "install-ansible.sh: community.sops collection is available" {
    run in_ctr 'ansible-galaxy collection list community.sops'
    [ "$status" -eq 0 ]
    [[ "$output" == *"community.sops"* ]]
}

@test "install-ansible.sh: ansible decrypts an age-encrypted sops file" {
    run in_ctr '
        age-keygen -o key.txt 2>/dev/null &&
        printf "token: s3cr3t\n" >plain.yaml &&
        sops encrypt --age "$(age-keygen -y key.txt)" plain.yaml >secret.sops.yaml &&
        ! grep -q s3cr3t secret.sops.yaml &&
        SOPS_AGE_KEY_FILE=/tmp/key.txt ansible localhost -m debug \
            -a "msg={{ (lookup(\"community.sops.sops\", \"/tmp/secret.sops.yaml\") | from_yaml).token }}"'
    [ "$status" -eq 0 ]
    [[ "$output" == *'"msg": "s3cr3t"'* ]]
}

@test "install-ansible.sh: depends on the published ansible feature and on sops, installing neither" {
    run jq -r '.dependsOn | keys[]' "$BATS_TEST_DIRNAME/../devcontainer-feature.json"
    [[ "$output" == *"devcontainers-extra/features/ansible:2"* ]]
    [[ "$output" == *"tomgrv/devcontainer-features/sops:11"* ]]
    ! grep -qE 'apt-get|pipx|releases/download' "$BATS_TEST_DIRNAME/../install-ansible.sh"
}
