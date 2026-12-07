---
applyTo: '**'
description: 'Agent governance: discover context, classify its freshness, record decisions, report in the standard format.'
---

<!-- @format -->

## Governance Rules

Applies when `.governance/` exists. Master prompt: the project's agent instructions.

- Discover before acting: read `.governance/`, `agent/mandate.md`, `agent-context.yaml`, `docs/decisions/`, open issues and PRs.
- Context is Current only if explicitly reviewed within 30 days (`.governance/context-policy.md`). Never invent strategy, KPIs, authority or ownership; mark them Missing and ask once, in one consolidated list.
- Never update a review date because you read a file.
- Significant decisions go in `docs/decisions/`. Keep recommendations, assumptions and approved decisions apart.
- Report as: executive summary, progress with evidence, decisions, risks and blockers, next actions, context health, human intervention (or "No human intervention required.").
- The repo's own rules (`CLAUDE.md`, other instructions) win on conventions.
