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
    grep -q 'sops exec-env .*secrets.sops.env' "$WF"
}

@test "sets EDITOR for sops edit" {
    run jq -r '.containerEnv.EDITOR' "$DIR/devcontainer-feature.json"
    [ "$output" = "code --wait" ]
}

# bin/ scripts against stub sops/terraform that just print what they would run.
# Needs the zz-* suite (zz-args, zz-log) from tomgrv/scripts on PATH.
run_tf() {
    mkdir -p "$BATS_TEST_TMPDIR/bin" "$BATS_TEST_TMPDIR/repo/terraform"
    printf '#!/bin/sh\nshift 2; sh -c "$1"\n' >"$BATS_TEST_TMPDIR/bin/sops"
    printf '#!/bin/sh\necho "terraform $*"\n' >"$BATS_TEST_TMPDIR/bin/terraform"
    chmod +x "$BATS_TEST_TMPDIR/bin/"*
    cd "$BATS_TEST_TMPDIR/repo"
    for f in "$DIR"/bin/*.sh; do ln -sf "$f" "$BATS_TEST_TMPDIR/bin/$(basename "$f" .sh)"; done
    PATH="$BATS_TEST_TMPDIR/bin:$PATH" tf "$@" 2>/dev/null
}

@test "tf: wraps terraform in the chosen root" {
    command -v zz-args >/dev/null || skip "zz-args not on PATH"
    run run_tf apply -auto-approve
    [ "$output" = "terraform -chdir=. apply -auto-approve" ]
    TF_ROOT=infra run run_tf -p other plan
    [ "$output" = "terraform -chdir=other plan" ]
    TF_ROOT=infra run run_tf plan
    [ "$output" = "terraform -chdir=infra plan" ]
}

@test "tf tenant: init, plan, apply, output and set" {
    command -v zz-args >/dev/null || skip "zz-args not on PATH"
    run run_tf tenant init acme
    [ "$output" = "terraform -chdir=. init -reconfigure -backend-config=backend.hcl -backend-config=tenants/acme/state.hcl" ]
    run run_tf tenant plan acme
    [ "$output" = "terraform -chdir=. plan -var-file=tenants/common.tfvars -var-file=tenants/acme/tenant.tfvars -out=tenants/acme/tenant.tfplan" ]
    run run_tf tenant apply acme
    [ "$output" = "terraform -chdir=. apply tenants/acme/tenant.tfplan" ]
    run run_tf tenant output acme -json
    [ "$output" = "terraform -chdir=. output -json" ]
    run run_tf tenant apply
    [ "$status" -ne 0 ]
    run_tf tenant set beta
    [ "$(cat .tenant)" = beta ]
    run run_tf tenant apply
    [ "$output" = "terraform -chdir=. apply tenants/beta/tenant.tfplan" ]
    run_tf tenant set
    [ ! -e .tenant ]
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
