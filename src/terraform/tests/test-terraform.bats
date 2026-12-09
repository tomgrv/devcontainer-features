#!/usr/bin/env bats
# Static checks: the feature wires sops + the official terraform feature, and the
# stub workflow plans on develop and applies on main behind an environment.

DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"
WF="$DIR/stubs/.github/workflows/release-terraform.yml"

@test "depends on sops" {
    run jq -r '.dependsOn | keys[]' "$DIR/devcontainer-feature.json"
    [ "$status" -eq 0 ]
    [[ "$output" == *"tomgrv/devcontainer-features/sops:11"* ]]
}

@test "relies on the published terraform and sops features, installing neither" {
    run jq -r '.dependsOn | keys[]' "$DIR/devcontainer-feature.json"
    [[ "$output" == *"devcontainers/features/terraform:1"* ]]
    [ ! -e "$DIR/install-terraform.sh" ] && [ ! -e "$DIR/install-sops.sh" ]
    # and sops itself comes from devcontainers-extra
    run jq -r '.dependsOn | keys[]' "$DIR/../sops/devcontainer-feature.json"
    [[ "$output" == *"devcontainers-extra/features/sops:1"* ]]
}

@test "workflow plans on develop and applies on main in an environment" {
    grep -q "github.ref_name == 'develop'" "$WF"
    grep -q "github.ref_name == 'main'" "$WF"
    grep -q 'terraform.* plan ' "$WF"
    grep -q 'terraform.* apply ' "$WF"
    grep -q 'environment: production' "$WF"
}

@test "skipped release matrix jobs use static names and active jobs keep tenant names" {
    grep -q "name:.*github.ref_name == 'develop'.*matrix.tenant.*'Plan'" "$WF"
    grep -q "name:.*github.ref_name == 'main'.*matrix.tenant.*'Apply'" "$WF"
}

@test "workflow decrypts secrets with sops using SOPS_AGE_KEY" {
    grep -q 'secrets.SOPS_AGE_KEY' "$WF"
    grep -q 'sops exec-env .*secrets.sops.env' "$WF"
}

@test "sets EDITOR for sops edit" {
    run jq -r '.containerEnv.EDITOR' "$DIR/devcontainer-feature.json"
    [ "$output" = "code --wait" ]
}

@test "installs tf from a versioned tomgrv/scripts ref" {
    grep -qE 'ZZ_ORIGIN_REF:-v[0-9]+' "$DIR/install-scripts.sh"
    grep -q '^zz-use tf$' "$DIR/install-scripts.sh"
}

@test "release-plan reports terraform validate through tomgrv/actions setup-reviewdog" {
    grep -q 'tomgrv/actions/setup-reviewdog@v5' "$WF"
    grep -q 'reviewdog -f=rdjsonl' "$WF"
}

@test "workflow runs once per detected tenant with the tf-tenant-* arguments" {
    grep -q 'tenants/\*/tenant.tfvars' "$WF"
    grep -q 'fromJSON(needs.release-tenants.outputs.tenants)' "$WF"
    grep -q 'backend-config=$t/state.hcl' "$WF"
    grep -q 'var-file=tenants/common.tfvars -var-file=$t/tenant.tfvars -out=$t/tenant.tfplan' "$WF"
}

@test "workflow reads the terraform root from package.json config.terraform.root like tf" {
    grep -q "config.terraform.root" "$WF"
}

@test "workflow still reads the legacy config.terraform.path like tf, with a warning" {
    grep -q "config.terraform.path" "$WF"
    grep -q "::warning::" "$WF"
}
