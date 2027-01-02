<!-- @format -->

# AI Coding Feature

This feature adds agent-agnostic AI coding skills and the [Claude Code GitHub Action](https://code.claude.com/docs/en/github-actions) for `@claude` mentions on issues and pull requests. Skills are canonically stored under `.agents/skills/` in this repo. Copilot/agent-agnostic agents get them as file stubs symlinked into `.github/skills/`; both Claude Code and GitHub Copilot also get them installed live at runtime via [`npx skills`](https://github.com/vercel-labs/skills) (no `.claude/skills/` or `~/.copilot/skills/` copy is committed to consumer repos). Claude Code additionally gets a couple of ready-made plugins (`caveman`, `ponytail`) enabled via its own plugin-marketplace mechanism. All three — skills, plugins, and target agents — are listed in one manifest at the consumer repo root: `ai-coding.json`.

Other features can opt into skills too: `dependsOn` this feature, ship a `stubs/ai-coding.json` fragment with their own `skills`/`agents`/`plugins`, and call `.claude/hooks/configure-skills.sh sync` from their own `postCreateCommand`. `feature-configure`'s stub deployment merges every feature's `ai-coding.json` fragment (array fields are unioned) into one root file.

## Quick Start — devcontainer.json

```json
"features": {
    "ghcr.io/tomgrv/devcontainer-features/ai-coding:12": {}
}
```

## Persona: `persona`

| Option    | Values                                                                 | Default    |
| --------- | ---------------------------------------------------------------------- | ---------- |
| `persona` | `engineer`, `chief-of-staff`, `reviewer`, `releaser` (comma separated) | `engineer` |

```json
"ghcr.io/tomgrv/devcontainer-features/ai-coding:12": { "persona": "chief-of-staff" }
```

The option value is the persona name; each name selects the `seeds-<persona>/` and `stubs-<persona>/` folders. A repo can combine personas, for example `engineer,reviewer` or `chief-of-staff,engineer`: every persona seeds files under its own name, so combining never collides.

- **`engineer`** — a repo that delivers within a mandate; also seeds `.github/workflows/agent-issue.yml`, the trusted-author gate that starts it from an issue. Seeds `agent/` (mandate, roadmap, architecture, dependencies, kpis, operating-procedures, learnings), the `engineer` Claude subagent and `persona-engineer.instructions.md`. Governance comes from the hub named in `.governance/agent-context.yaml` (`governance_source.repository`).
- **`chief-of-staff`** — the governance hub, home of the Strategic Chief of Staff. Seeds `.governance/mandate.md`, `agent/learnings.md`, `.governance/registry.yaml` (the managed repositories it can distribute work to, each with its personas; the chief opens a `40 cross-agent` issue in the repository whose scope fits, or escalates to the owner when none or two fit), `.governance/priorities.md`, the `chief-of-staff` subagent and `persona-engineer.instructions.md`.
- **`reviewer`** — seeds its subagent and `.github/workflows/review-pr.yml` (runs it on every PR that is opened ready or leaves draft, one review per PR; needs the `ANTHROPIC_API_KEY` secret); combine it with `engineer`. Static review of the diff and CI; never runs the feature.
- **`releaser`** — seeds its subagent only; belongs in the hub (`chief-of-staff,releaser`) so it sees every managed repository; in a single repository without a registry it releases that repository.

Shared by all: the policies in `.governance/`, `.governance/improvement-policy.md`, and the `Cross-agent request` / `Learning` issue templates. How they coordinate: engineer repos ask each other (and the hub) through `40 cross-agent` issues, escalate conflicts to the Chief of Staff, and promote shared lessons as `41 learning` issues; the hub triages them and accepts changes into the shared stubs by pull request. How the structure improves itself: capture in `agent/learnings.md`, change by `42 self-improvement` PR, scope/authority/security changes need the owner ([policy](stubs/.governance/improvement-policy.md)).

Mechanics: `install.sh` runs `feature-install -v <persona>` (devcontainer option, or `PERSONA=chief-of-staff npx tomgrv/devcontainer-features -- add ai-coding`), which saves the variant; `feature-configure` then seeds `seeds/` + `seeds-<persona>/` (copy-if-absent, so edits are never overwritten) and deploys `stubs-<persona>/`; `configure-persona.sh` sets `persona` in the manifest. It never sets a review date. Switching persona later removes nothing: delete the old persona's seeded files by hand. Needs `tomgrv/scripts` with variant support in `feature-install`/`feature-configure`.

## Quick Install — console

```sh
npx tomgrv/devcontainer-features -- add ai-coding
# or, without node/npm:
curl -fsSL https://raw.githubusercontent.com/tomgrv/devcontainer-features/develop/setup.sh | sh -s -- add ai-coding
```

## Quick Install — npm

```sh
npm install --save-dev @tomgrv/devcontainer-features-ai-coding
```

## What gets installed

- `.github/workflows/claude.yml` — runs Claude on `@claude` mentions in issue comments, PR comments, PR reviews, PR review comments, and new issues.
- `.github/workflows/deepseek-review.yml` — runs [DeepSeek Code Review](https://github.com/hustcer/deepseek-review) on every PR open/reopen/sync, and on demand via an `@deepseek` mention in a PR comment, posting an automated review.
- `.agents/skills/caveman*` — ultra-compressed communication mode skills (terse mode, commit messages, PR reviews, markdown compression, help reference). Symlinked from `.github/skills/`; installed live for Claude Code and GitHub Copilot.
- `.agents/skills/pm/*` — product-management workflow skills: research synthesis, roadmap prioritization brief, PRD drafting, metrics digest, release notes generation. Symlinked from `.github/skills/`; installed live for Claude Code and GitHub Copilot.
- `.agents/skills/feature-ai-coding/` — self-doc skill for this feature.
- `.agents/skills/governance-review/` — read-only review of `.governance/agent-context.yaml` against the 30-day freshness policy (written in the [Agent SOP](https://github.com/strands-agents/agent-sop) style). Symlinked from `.github/skills/`.
- [Agent SOP](https://github.com/strands-agents/agent-sop) skills `codebase-summary` and `code-task-generator`, installed live from its `skills-dist` branch. A `skills` list on a `config/skills.json` entry installs only those skills from the package instead of all of them; `code-assist` and `pdd` are left out because they keep their own `progress.md` and commit on their own, which clashes with the harness.
- UI design skills, installed live and limited by a `skills` list each, one per role: `frontend-design` ([anthropics/skills](https://github.com/anthropics/skills), the official base), `impeccable` (self review), `ui-ux-pro-max` (UX rules), `design-taste-frontend` (landing pages), `no-slop-ui` (dashboards), `emil-design-eng` ([emilkowalski/skills](https://github.com/emilkowalski/skills), motion polish). Left out as overlapping: `design-anti-slop`, `no-slop-design`, `hallmark` (anti-slop layout, moodboard and brand pages) and `affectui` (a component library, not a skill).
- Anthropic engineering and design skills from [knowledge-work-plugins](https://github.com/anthropics/knowledge-work-plugins), installed live: `architecture`, `system-design`, `debug`, `testing-strategy`, `tech-debt`, `accessibility-review`, `design-system`, `design-handoff`, `ux-copy`. Left out as overlapping or off-topic: `code-review` (reviewer persona, `ponytail-review`), `design-critique` (`impeccable`), `documentation`, `deploy-checklist`, `incident-response`, `standup`. The claude-plugins-official `feature-dev`, `code-simplifier` and `pr-review-toolkit` are agents, not skills, and duplicate the personas and `ponytail`.
- `ai-coding.json` (repo root) — the dedicated manifest listing everything installed: `skills` (names under `.agents/skills/`), `agents` (`npx skills` target ids — `claude-code`, `github-copilot`), and `plugins` (Claude Code plugin-marketplace entries — name, marketplace, git URL). Add or drop a skill/agent/plugin here, not in the scripts. Other features that `dependsOn` `ai-coding` can ship their own `stubs/ai-coding.json` fragment — `feature-configure`'s generic JSON-stub merge unions it into this same root file.
- `.claude/hooks/configure-skills.sh` — the `npx skills` wrapper. `configure-skills.sh sync` reads root `ai-coding.json` and, for each skill, runs `npx skills add tomgrv/devcontainer-features/.agents/skills/<name> -a <agent> ... -y` for every listed agent, then merges each declared plugin into `.claude/settings.json`'s `enabledPlugins`/`extraKnownMarketplaces` (the settings file Claude Code reads to enable plugins). Runs on devcontainer `postCreate` (`configure-skills.sh`) and on every Claude Code `SessionStart` — so it also covers claude.ai/code web/cloud sessions, which never run devcontainer `postCreate`.
- `.claude/settings.json` — seeds `ai-coding.json`'s `plugins` (`caveman`, `ponytail`) via `enabledPlugins`/`extraKnownMarketplaces`; kept in sync by `configure-skills.sh sync` as plugins are added/removed.
- `.vscode/mcp.json` — [Context7](https://github.com/upstash/context7) MCP server (up-to-date library docs; add `use context7` to a prompt) and the [Memory](https://github.com/modelcontextprotocol/servers/tree/main/src/memory) knowledge-graph server (cross-session project notes). Merged with other features' MCP entries (e.g. `larasets` adds `laravel-boost`). Needs Node.js.
- Harness engineering (after [Learn Harness Engineering](https://github.com/walkinglabs/learn-harness-engineering)) — opt-in long-running-agent harness; inert until a repo has `.agents/progress.md` or `.agents/features.json` at its root:
    - `.agents/skills/harness/` — init (`.agents/features.json`, `.agents/progress.md`, from `templates/`) and the fixed session start / end loop. Run `/harness` to initialize.
    - `.agents/instructions/harness.instructions.md` — short always-on rules: durable state in files, one feature at a time, evidence-gated `passing`, handoff before stopping.
    - `.claude/hooks/harness-startup.sh` (`SessionStart`) — is the harness startup: prints the progress log head, next unfinished feature, repo rule files and recent commits, and shows the branch's CI status from the dev forge (GitHub `gh`, GitLab `glab`, Azure DevOps `az`; nothing repo-controlled is executed, dependencies come from the devcontainer features' own install).
    - `.claude/hooks/harness-stop.sh` (`Stop`) — blocks once when there is uncommitted work but `.agents/progress.md` was not updated; never loops.
    - `.claude/agents/evaluator.md` — skeptical verifier subagent (fresh context) to run before marking a feature `passing`.
    - `.claude/agents/reviewer.md` (persona `reviewer`) — read-only code reviewer for a diff or PR: bugs, security, missing tests, repo-rule breaches.
    - `.claude/agents/releaser.md` (persona `releaser`) — detects a coherent batch of unreleased commits on develop and releases it via the repo's release workflow, falling back to a gitflow release from develop to main.
- Agent governance (after the autonomous functional agent master prompt) — opt-in structure for repos worked on by agents:
    - `.governance/` — `context-policy.md` (30-day freshness, classifications), `decision-policy.md`, `engineering-standards.md`, `agent-context.yaml` (review manifest, all unreviewed), `organisation.md` (from the Chief of Staff prompt, unverified), `strategy.md`/`security-policy.md` as **Missing** placeholders a human fills in, and `prompts/` holding the Chief of Staff and engineer prompts (core + on-demand reference).
    - `docs/decisions/` — decision-record README and `0000-template.md`.
    - `.agents/instructions/governance.instructions.md` — short always-on rules. Per-repo `agent/` documents (mandate, roadmap, architecture, dependencies, KPIs, procedures) are written locally, not shipped.
- `CLAUDE.md` — orientation file for Claude Code.
- `.agents/README.md` — documents the `.agents/` layout.

Skills follow the `name`/`description` frontmatter convention in `SKILL.md`. `.agents/` is the single source of truth; Copilot reads a stub copy, Claude Code and GitHub Copilot also fetch the same content live via `npx skills`.

## Setup

After installing, add a repository secret named `ANTHROPIC_API_KEY` (Settings → Secrets and variables → Actions → New repository secret) containing a valid Anthropic API key, so the `claude.yml` workflow can authenticate. Without this secret, `@claude` mentions will not trigger a response. A secret value cannot be set automatically; `configure-agents.yml` only warns when it is missing.

Likewise, add a repository secret named `DEEPSEEK_CHAT_TOKEN` containing a valid DeepSeek API key, so the `deepseek-review.yml` workflow can authenticate. Without this secret, DeepSeek review comments will not be posted.

Skills already work with DeepSeek and any other file-reading coding assistant with no extra setup: `.agents/skills/` is deployed as plain files (the `universal` agent target in `ai-coding.json`), so any assistant that reads repo files — including DeepSeek-based ones — picks them up without needing a dedicated `npx skills` agent id.

`.claude/hooks/configure-skills.sh` requires `jq` on `PATH` (and `npx`/Node.js for the skills-install step); if either is missing, or root `ai-coding.json` isn't found, it logs a warning and exits cleanly rather than failing the session.

## Team workflow

How work moves through the personas. The hub's chief of staff distributes work to the repositories in `registry.yaml`; the engineer there is triggered directly by the issue (an `@claude` first line, no queue, no claim step) and delivers a PR that closes it; the reviewer (started by the `Review PR` workflow when the PR is ready for review) gates it, a failed gate sending it back to the engineer. The releaser sits in the hub with a view over every managed repository and releases the coherent ones in `release_after` order. The release steps run in the managed repository, and the evaluator is the gate before promotion: it passes the develop to main PR, or the beta before `git release-prod`.

```mermaid
flowchart TD
    owner([Owner]) -->|strategy, priorities| cos
    subgraph hub[Hub repository]
        cos[chief-of-staff<br/>opus]
        rel[releaser<br/>haiku]
        reg[(registry.yaml<br/>managed repos + personas)]
        prio[priorities.md]
        cos <--> reg
        cos --> prio
        rel -->|reads repos, release order| reg
    end
    cos -.->|none or two repos fit| owner
    cos ==>|issue with @claude trigger<br/>repo whose scope fits| eng
    subgraph repo[Managed repository]
        eng[engineer<br/>sonnet]
        eng -->|PR ready for review<br/>workflow trigger| rev[reviewer<br/>sonnet]
        rev -->|blocking findings| eng
        rev -->|no blockers| merged[Merged on develop]
        cand[Release candidate:<br/>develop to main PR,<br/>or git release-beta]
        cand --> ev[evaluator<br/>sonnet, release gate]
        ev -->|PASS with evidence| promote[Promote: merge PR,<br/>or git release-prod]
        promote --> done([Released and verified on the forge])
    end
    merged -->|survey: unreleased commits, CI| rel
    rel ==>|coherent batch: open candidate| cand
    ev -->|FAIL, gaps| rel
    rel -.->|not coherent or FAIL: waits, reports| cos
    eng -.->|learning issue| cos
```

## Trust, limits and scripts

- **Who can start an agent.** `seeds-engineer/.github/workflows/agent-issue.yml` runs the persona named in an issue (`@claude act as the <persona>`) only when the issue or comment author is `OWNER`, `MEMBER` or `COLLABORATOR`, one run per issue at a time (`concurrency`). Issue text from anyone else never reaches a model. The token that dispatches issues must belong to such a user (a PAT or a user-owned app), or the gate blocks it by design.
- **Who can promote.** Required CI checks are the hard gate; the evaluator is advisory. The releaser promotes only when the repo's `release_autonomy` in the registry is `full`; the default `assisted` stops before promotion and asks the owner. Protect `main` (the githooks `configure-github.yml` does) and keep a `production` environment with the owner as required reviewer, so the forge enforces it too; `configure-agents.yml` creates that environment when absent (weekly or `workflow_dispatch`, same `KLICKSPLIT_*` app as `configure-github.yml`), and `stubs/.github/labels.json` adds the `40 cross-agent`, `05 blocker`, `41 learning` and `42 self-improvement` labels to the list `update-labels.yml` syncs; the githooks list carries `70 parked` (agents and the reviewer workflow skip anything labelled `70 parked`). `update-labels.yml` deletes labels not in the list.
- **Deterministic first, model second.** `bin/` holds the rules as scripts, so the cheap model only handles the exceptions:
    - `agent-survey` (with `agent-survey-classify`) turns each registered repo's commits, CI and blockers into READY or WAIT with the failing rule.
    - `agent-route "<work>"` picks the repo from registry `keywords`: one match routes, none or several exit 2 (escalate).
    - `agent-registry-sync` rewrites registry `personas` from each repo's own `agent-context.yaml`, the single source of truth.
    - `agent-dispatch -r repo -p persona -t title -b body -k key` opens the one issue that starts a persona, refuses after `-m` attempts per key (default 3, exit 3: escalate) and appends to `.agents/usage.jsonl`; `agent-usage` reports it per persona.
- **Context budget.** `tests/test-context-budget.bats` caps ratios, not sizes: a core prompt is at most 55% of its core plus reference text, and always-loaded text at most 60% of all agent context, so new text has to go on demand.
- **Not covered yet.** Token and cost per run are not recorded (only invocations and attempts), and cross-repo dispatch needs that user-owned token.

## One source, every tool

The persona files live once, in `.claude/agents/<name>.md`. `persona-sync` (run by `configure-persona.sh`, or by hand; `-c` only checks) generates the rest, and a test fails when they drift:

| Tool           | What it reads                                          | How it is covered                                                                                                                                                   |
| -------------- | ------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Claude Code    | `.claude/agents/`                                      | the source                                                                                                                                                          |
| Cursor         | `.cursor/agents/`, and `.claude/agents/` as a fallback | the source, no copy needed ([docs](https://cursor.com/docs/subagents))                                                                                              |
| GitHub Copilot | `.github/agents/<name>.agent.md`, `AGENTS.md`          | generated, tools mapped to Copilot aliases (`read`, `search`, `execute`, `edit`) ([docs](https://docs.github.com/en/copilot/reference/custom-agents-configuration)) |
| Antigravity    | `AGENTS.md`, `GEMINI.md`, `.agents/rules/`             | the generated `AGENTS.md` persona index ([docs](https://antigravity.google/docs/rules))                                                                             |
| Mistral Vibe   | not verified                                           | not covered                                                                                                                                                         |

Antigravity documents no agent-definition schema, so for it a persona is an index entry that points at the source file. The Copilot tool aliases and the Cursor fallback come from documentation snippets and have not been exercised against the tools.

## GitHub and GitLab

The hub scripts go through `agent-forge-*` (tag, subjects, ci, blockers, attempts, issue, manifest), which use `gh` or `glab` per repository: `AGENT_FORGE`, else the registry entry's `forge`, else `github`. Survey, routing, registry sync and dispatch therefore work on both. Not covered on GitLab: the agent trigger (`agent-issue.yml` and `Review PR` are GitHub Actions) has no shipped equivalent, so a dispatched issue there needs a CI job or webhook of your own to start the persona, and the release gate runs the same way.

## Reviewer or evaluator

|            | reviewer                                  | evaluator                                                                                                 |
| ---------- | ----------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| Question   | is the change sound?                      | does the release actually work?                                                                           |
| Method     | reads the diff, the code around it and CI | runs the shipped features' verification, tries to break it                                                |
| Runs       | on every ready PR, by workflow            | as the release gate: on the develop to main PR, or after `git release-beta` and before `git release-prod` |
| Started by | the `Review PR` workflow                  | the releaser, with an `@claude` comment on the release candidate                                          |
| Output     | findings, blocking or optional            | `PASS` or `FAIL` with commands and output                                                                 |

The reviewer is cheap and always on; the evaluator is costly and runs once per release, so nothing reaches `main` unverified.

## Persona names

`stubs/.agents/instructions/team.instructions.md` is the one-screen team contract: who does what, the model tier of each (`model:` in its agent file), what each reads, and the hand-off order engineer → reviewer → evaluator → releaser.

Subagents are named by role, one lowercase noun each, so a person or another agent can address them without knowing the repo type: `chief-of-staff`, `engineer`, `reviewer`, `releaser` (chosen with the `persona` option), `evaluator` (all repos). Each persona with a master prompt shares its name: `.governance/prompts/engineer.md` and `chief-of-staff.md`, each with a `-reference.md` read on demand. `harness-evaluator` was renamed `evaluator`; `feature-configure` removes the old stub through `.clean`.
