<!-- @format -->

# 0001. Deploy the agent governance structure through the ai-coding feature

- Date: 2026-12-07
- Status: Proposed
- Kind: Recommendation (agent proposal; the owner has asked for the deployment but has not approved this design)
- Owner: the human owner

## Context

The owner asked to deploy the master-prompt structure (`.governance/`, `agent/`, `docs/`) "with ai-coding" across `devcontainer-features`, `devcontainer-template` and `devcontainer-terraform`. The prompt prefers a dedicated governance repository for multi-repo organisations; none exists.

## Options considered

1. Dedicated governance repository (no repo designated yet).
2. Generic policy files shipped as `ai-coding` stubs, per-repo `agent/` documents local. Reuses the existing stub and sync mechanism.
3. Copy files by hand into each repo (drifts).

## Chosen option and rationale

Working assumption: option 2. Policies come from the master prompt and are identical everywhere, so stubs keep them in sync. Strategy, organisation and security stay Missing placeholders. `.governance/agent-context.yaml` has `governance_source: null` until the owner picks a shared repository.

## Consequences and trade-offs

Consumers of `ai-coding` receive the governance files after the next release to `main`. Consumers that only want skills get extra files. A dedicated governance repo can replace the placeholders later without changing the layout.
