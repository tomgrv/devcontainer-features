# Progress Log

Session log for long-running agent work (harness: `.agents/skills/harness`). Read at session start, update before handoff.

## Current Verified State

- Standard startup: `SessionStart` hook (prints this state and the forge CI status; deps come from the devcontainer features)
- Standard verification: CI on the forge (`Tests green` in `.github/workflows/test-workspaces.yaml` runs every workspace); locally `bats -r tests src`
- Active feature: `gov-001` (governance structure, in review). Highest-priority actionable feature otherwise: `release-001` (`ci-001` is blocked on the Klicksplit service)
- Current blocker: the Klicksplit service (flekskit module, `KLICKSPLIT_URL` repository variable) is not deployed or configured, so `configure-github` cannot make `Tests green` required on `develop`. The workflows no longer read `KLICKSPLIT_CLIENT_ID` / `KLICKSPLIT_APP_KEY`

## Session Log

### Session 006

- Date: 2026-12-09
- Goal: `ai-coding` repoType option (`gov-002`)
- Completed: option `repoType` (harness|functional), `configure-repotype.sh`, seeds under `seeds/` + `seeds-<type>/` (variants handled by `feature-install -v` / `feature-configure`, tomgrv/scripts), `improvement-policy.md`, cross-agent and learning issue templates, startup hook prints the type, bats `test-repo-type.bats`
- Verification run: `bats src/ai-coding/tests` with mikefarah yq: all pass locally
- Known risk or unresolved issue: end-to-end `feature-configure` with the real zz-* suite only exercised in CI; improvement-policy authority table is a recommendation until the owner approves
- Next best step: owner picks the hub repository and states ownership so the registry and mandates can be filled

### Session 005

- Date: 2026-12-07
- Goal: deploy the master-prompt governance structure through `ai-coding` (`gov-001`)
- Completed: generic `.governance/`, `docs/decisions/`, `governance.instructions.md` as `ai-coding` stubs (root symlinks); local `agent/` docs; decision record 0001
- Verification run: see PR description
- Known risk or unresolved issue: strategy, organisation, security, KPIs, authority and Chief of Staff are Missing; the shared governance repository is undecided
- Next best step: the owner answers the clarification list, then mark reviewed documents in `.governance/agent-context.yaml`

### Session 004

- Date: 2026-12-04
- Goal: every feature has an install test (act, gitversion, minikube, scripting had none and CI only warned)
- Completed: `src/{act,gitversion,minikube,scripting}/tests/test-install-*.bats` (docker, common-utils then the feature on `mcr.microsoft.com/devcontainers/base:ubuntu`); `tests/feature-tests.bats` fails when a feature lacks a `test` script or `tests/*.bats`
- Verification run: `FEATURE_TEST_IMAGE=<devcontainers/base:ubuntu + local proxy CA> bats src/{scripting,minikube,gitversion}/tests` -> 8/8 ok; `bats tests/feature-tests.bats` -> ok, and fails naming `act` when its test script is removed
- Known risk or unresolved issue: act only verified in CI (sandbox blocks github.com/releases/latest). `feature-install` (tomgrv/scripts) logs a failed `install-*.sh` but exits 0, so a broken install still builds; tests catch it through their PATH checks
- Next best step: make `feature-install` propagate `install-*.sh` failures in tomgrv/scripts

### Session 003

- Date: 2026-12-04
- Goal: test the `ansible` feature (PR #257 merged without its install script ever running)
- Completed: `src/ansible/tests/test-install-ansible.bats` (docker, end to end); `install-ansible.sh` now aborts when the sops `latest` lookup fails instead of 404ing on `.../download/latest/`
- Verification run: `ANSIBLE_TEST_IMAGE=<ubuntu:24.04 + local proxy CA> bats src/ansible/tests/` -> 5/5 ok
- Known risk or unresolved issue: the `latest` sops lookup and the default `debian:bookworm-slim` image were only exercised in CI (local sandbox blocks github.com/releases/latest and deb.debian.org)
- Next best step: release `ansible` with the next `develop` -> `main` promotion

### Session 002

- Date: 2026-10-21
- Goal: align `.agents/features.json` with merged PRs
- Completed: `harness-001` -> passing (PR #231 merged, CI green on `e13ded4`); added `ci-000` and `ci-003` as passing (PR #226, released in v11.2.0); added `release-001` (harness not yet released to `main`)
- Verification run: JSON valid; statuses checked against `git log origin/develop`
- Evidence captured: develop history: `6c1329e` (#226) in release 11.2.0 (`c564ebe`), `bd24855` (#231) after it
- Known risk or unresolved issue: `ci-003` guard not yet seen on a live no-secret run
- Next best step: run the release skill (`release-001`)

### Session 001

- Date: 2026-10-21
- Goal: ship the harness to consumers (`ai-coding` stubs) and dogfood it here
- Completed: harness skill/instructions/hooks/evaluator agent; repo rules wired into startup and end-of-session; root state files
- Verification run: `bats src/ai-coding/tests tests` (all pass locally)
- Evidence captured: PR #231 CI green on `e04b0b3`
- Commits: see PR #231
- Known risk or unresolved issue: `Stop` hook blocks once per stop on a dirty tree without a progress update
- Follow-up (same session): generic conventions (minimal changes, Conventional Commits, branch/PR, format, tests) added to `harness.instructions.md`.
- Follow-up: state moved to `.agents/progress.md` + `.agents/features.json`; `init.sh` removed. Per review, the startup hook no longer runs repo-controlled commands: it prints the branch's CI status from the dev forge (`gh` / `glab` / `az`) instead of a `baseline` command. Harness skill registered in `src/ai-coding/config/skills.json` for consumers.
- Next best step: deploy the flekskit Klicksplit module and set `KLICKSPLIT_URL` (or the branch rule by hand), then loop-engineering skill (`harness-002`)
