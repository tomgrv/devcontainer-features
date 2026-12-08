<!-- @format -->

# Operating procedures

Status: **Unverified**. Procedures already documented elsewhere are linked, not copied.

- Branching and PRs: base `develop`; titles `<type>(devcontainer-features-<workspace>): <emoji> <description>` (`CLAUDE.md`).
- Validate: `npx prettier --write` on changed `.md`/`.yml`/`.json`; `bats -r tests src` (`.agents/instructions/repo.instructions.md`).
- Release: promote `develop` to `main` (`UPGRADING.md`, `/prod` and `/release` skills). Features publish to GHCR only from `main`; a feature merged to `develop` is not pullable until released.
- Session handoff: update `.agents/progress.md` and `.agents/features.json` (harness).
- Daily cycle, blockers and reporting: master prompt sections 8, 12, 13; policy files in `.governance/`.
