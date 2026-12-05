<!-- @format -->

# Terraform

Installs Terraform (via the official `devcontainers/features/terraform` feature) on top of the [`sops`](../sops/README.md) feature, so provider tokens and other secrets live in an age-encrypted `secrets.sops.env` in the Terraform directory and never in the repo in clear text.

## Quick Start — devcontainer.json

```json
"features": {
    "ghcr.io/tomgrv/devcontainer-features/terraform:11": {}
}
```

## Quick Install — console

```sh
npx tomgrv/devcontainer-features -- add terraform
```

## Options

- `terraformVersion` (string, default `latest`): Terraform release to install, e.g. `1.9.8` (checksum verified). Installed by this feature, not by `devcontainers/features/terraform`.
- `sopsVersion` (string, default `latest`): sops release, e.g. `v3.9.4`. Same option as the [`sops`](../sops/README.md) feature, which this one depends on; options cannot be forwarded to a dependency, so a pinned version is installed over the one `sops` put in place.

## Usage

```sh
tf plan
```

## Workflow

`feature-configure terraform` deploys `.github/workflows/release-terraform.yml`:

- push to `develop`: `terraform validate` (findings reported with reviewdog through `tomgrv/actions/setup-reviewdog`) then `terraform plan`
- push to `main`: `terraform apply`, in the GitHub environment `production`. Add required reviewers to that environment to gate the apply.

**Tenants**: every `$TF_ROOT/tenants/<name>/tenant.tfvars` found makes both jobs run once per tenant (a matrix), with the same arguments as `tf tenant init|plan|apply` (`backend.hcl` + `tenants/<name>/state.hcl`, `tenants/common.tfvars` + `tenants/<name>/tenant.tfvars`). On `main` each tenant is planned then applied from its saved `tenant.tfplan`, one at a time; as the job uses the `production` environment, each tenant waits for its own approval. Without tenants, Terraform runs once on `$TF_ROOT`.

Both run `terraform` in `TF_ROOT` (resolved like `tf`: `package.json` `.config.terraform.path`, else the repository root) under `sops exec-env "$TF_ROOT/secrets.sops.env"`, so every variable in that file (`GITHUB_TOKEN`, `TF_VAR_*`, backend credentials…) reaches Terraform. Configure the backend in your Terraform code: state must be remote, as runners are ephemeral.

Required repository secret: `SOPS_AGE_KEY`, the age private key (the content of `~/.config/sops/age/keys.txt`) matching a recipient in `.sops.yaml`.

## `tf` helper and tenants

`tf` and the `tf-tenant-*` scripts live in [`tomgrv/scripts`](https://github.com/tomgrv/scripts) (v6) and are installed with this feature (`install-scripts.sh`, via `zz-use tf`). `tf` runs Terraform from `<dir>/secrets.sops.env`-decrypted env: `sops exec-env <dir>/secrets.sops.env "terraform -chdir=<dir> $*"`. `<dir>` is `-p <dir>`, else `package.json` `.config.terraform.path`, else `$TF_ROOT`, else the current directory. `EDITOR` is set to `code --wait` so `sops edit` works.

| Command                    | Runs                                                                                                                          |
| -------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| `tf tenant init [name]`    | `tf init -reconfigure -backend-config=backend.hcl -backend-config=tenants/<name>/state.hcl`                                   |
| `tf tenant plan [name]`    | `tf plan -var-file=tenants/common.tfvars -var-file=tenants/<name>/tenant.tfvars -out=tenants/<name>/tenant.tfplan`            |
| `tf tenant apply [name]`   | `tf apply tenants/<name>/tenant.tfplan`                                                                                       |
| `tf tenant output [name]`  | `tf output …` (a leading non-flag argument is the tenant, so output names go after `tf tenant set`)                           |
| `tf tenant set [name]`     | stores the tenant in `<dir>/.tenant` (git-ignored), used when `[name]` is omitted; without a name it forgets it                                             |

`TF_ROOT` is the one variable carrying that directory: `tf` exports it to the `tf-tenant-*` scripts (run them through `tf tenant …`) and the workflow sets it for its jobs. Terraform and GitHub Actions define no standard variable for this (Terraform has the `-chdir` flag, `tomgrv/actions` the `working-directory` input defaulting to the repository root), hence the `.`/repository-root default.
