<!-- @format -->

# Terraform

Installs Terraform (via the official `devcontainers/features/terraform` feature) on top of the [`sops`](../sops/README.md) feature, so provider tokens and other secrets live in an age-encrypted `.env.sops` and never in the repo in clear text.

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

## Usage

```sh
sops exec-env .env.sops 'terraform plan'
```

## Workflow

`feature-configure terraform` deploys `.github/workflows/release-terraform.yml`:

- push to `develop`: `terraform plan`
- push to `main`: `terraform apply`, in the GitHub environment `production`. Add required reviewers to that environment to gate the apply.

Both run `terraform` at the repository root (change `TF_DIR` in the workflow for another directory) under `sops exec-env .env.sops`, so every variable in `.env.sops` (`GITHUB_TOKEN`, `TF_VAR_*`, backend credentials…) reaches Terraform. Configure the backend in your Terraform code: state must be remote, as runners are ephemeral.

Required repository secret: `SOPS_AGE_KEY`, the age private key (the content of `~/.config/sops/age/keys.txt`) matching a recipient in `.sops.yaml`.
