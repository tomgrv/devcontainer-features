<!-- @format -->

# Architecture

Status: **Unverified** (summary of the repository as found; the source of truth is the code and `CLAUDE.md`).

- npm-workspace monorepo of Dev Container features: `src/<feature>/` with `devcontainer-feature.json`, `install.sh`, `README.md`, optional `stubs/`, `config/`, `bin/`, `tests/` (bats). Features: act, ai-coding, ansible, common-utils, gateway, githooks, gitutils, gitversion, larasets, minikube, scripting, sops, terraform.
- Stubs are deployed into consumer repos by `feature-configure` / `feature-install` (from `tomgrv/scripts`), merged into existing files (JSON via json-merge, YAML via yaml-merge, otherwise `git merge-file`).
- `.agents/` is the single source of AI tooling; tool-specific paths are symlinks. The root of this repo dogfoods its own features.
- Distribution: GHCR packages `ghcr.io/tomgrv/devcontainer-features/<feature>:11`, published only from `main`. Releases promote `develop` to `main`.
- Governance layer (this change): generic files ship as `ai-coding` stubs (`.governance/`, `docs/decisions/`, `.agents/instructions/governance.instructions.md`); per-repo `agent/` documents are local.

Tests: `bats -r tests src`; CI in `.github/workflows/test-workspaces.yaml`.
