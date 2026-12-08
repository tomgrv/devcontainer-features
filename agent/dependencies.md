<!-- @format -->

# Dependencies and interfaces

Status: **Unverified**.

| Dependency                              | Direction  | Interface                                                            | Evidence                    |
| --------------------------------------- | ---------- | -------------------------------------------------------------------- | --------------------------- |
| `tomgrv/scripts`                        | upstream   | `zz-*` suite, `feature-install`, `feature-configure`, pinned to v6   | `UPGRADING.md`, PR 276      |
| `tomgrv/actions`                        | upstream   | reusable workflows and PR checks (`check-pr-format`)                 | `CLAUDE.md`                 |
| `tomgrv/devcontainer-template`          | downstream | consumes features via `devcontainer.json`; receives synced workflows | template README, PR 7 there |
| `tomgrv/devcontainer-terraform`         | downstream | generated from the template; receives synced workflows               | terraform PR 4              |
| Consumer repos (e.g. `perspikapps/vps`) | downstream | stub deployment, nightly `update-features` workflow                  | `UPGRADING.md`              |
| GHCR, GitHub Actions                    | platform   | feature publishing and CI                                            | `publish-features.yml`      |

Breaking renames and major bumps follow `UPGRADING.md`.
