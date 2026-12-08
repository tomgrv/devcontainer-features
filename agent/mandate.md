<!-- @format -->

# Mandate: devcontainer-features

Status: **Unverified**. Drafted from repository evidence (README, `CLAUDE.md`, `package.json`, workflows, `.agents/features.json`). Not yet confirmed by a human. Items marked **Missing** must not be filled in by an agent.

| Section             | Content                                                                                                                                                                                                                                |
| ------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Mission             | Reusable Dev Container features that give all of the owner's projects one common, opinionated development environment (README, `package.json` description). Source: evidence.                                                          |
| Functional scope    | The 13 features under `src/` (see [architecture](./architecture.md)), their stubs, install scripts, tests, release and publishing workflows, and the shared `.agents/` AI tooling.                                                     |
| Responsibilities    | Keep features installable and tested; publish features to GHCR from `main`; distribute stubs and workflows to consumer repos; maintain `.agents/` as the single source of AI tooling.                                                  |
| Explicit exclusions | **Missing**. Candidates, not decided: `tomgrv/scripts` and `tomgrv/actions` (upstream), consumer repositories (downstream).                                                                                                            |
| Decision authority  | **Missing**. Working assumption: the human owner decides; the Chief of Staff is the coordinating agent role in `.governance/prompts/chief-of-staff.md`. Software Engineering and DevOps are the closest functional roles (unassigned). |
| Reporting           | **Missing**. Report to the Chief of Staff, then the owner, in the master-prompt format (section 12).                                                                                                                                   |
| Owned repositories  | `tomgrv/devcontainer-features`. Sibling repos in the same project: `tomgrv/devcontainer-template`, `tomgrv/devcontainer-terraform` (own mandates there).                                                                               |
| Expected outcomes   | **Missing**. See [roadmap](./roadmap.md) for what the repository already tracks, and [kpis](./kpis.md).                                                                                                                                |

## Rules that already exist and stay authoritative

`CLAUDE.md` (feature pattern, minimal-change discipline, PR base `develop`, PR title scopes, Conventional Commits + devmoji), `.agents/instructions/`, and `UPGRADING.md` for breaking changes.
