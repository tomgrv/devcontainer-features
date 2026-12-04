#!/usr/bin/env bats
# Static checks: the feature wires sops + the official terraform feature, and the
# stub workflow plans on develop and applies on main behind an environment.

DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"
WF="$DIR/stubs/.github/workflows/release-terraform.yml"

@test "depends on the official terraform feature and on sops" {
    run jq -r '.dependsOn | keys[]' "$DIR/devcontainer-feature.json"
    [ "$status" -eq 0 ]
    [[ "$output" == *"devcontainers/features/terraform:1"* ]]
    [[ "$output" == *"tomgrv/devcontainer-features/sops:11"* ]]
}

@test "workflow plans on develop and applies on main in an environment" {
    grep -q "github.ref_name == 'develop'" "$WF"
    grep -q "github.ref_name == 'main'" "$WF"
    grep -q 'terraform.* plan ' "$WF"
    grep -q 'terraform.* apply ' "$WF"
    grep -q 'environment: production' "$WF"
}

@test "workflow decrypts secrets with sops using SOPS_AGE_KEY" {
    grep -q 'secrets.SOPS_AGE_KEY' "$WF"
    grep -q 'sops exec-env .env.sops' "$WF"
}
