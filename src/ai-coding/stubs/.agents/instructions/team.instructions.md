---
applyTo: '**'
description: 'The agent team: who does what, with which model, how work is handed over.'
---

<!-- @format -->

## Agent team

| Persona          | Does                          | Model  |
| ---------------- | ----------------------------- | ------ |
| `chief-of-staff` | triage, priorities, conflicts | opus   |
| `engineer`       | implements within its mandate | sonnet |
| `reviewer`       | read-only diff review         | sonnet |
| `evaluator`      | tries to refute "done"        | sonnet |
| `releaser`       | hub: releases coherent repos  | haiku  |

- Order: engineer, reviewer, evaluator per repo, then the hub's releaser. Hand over by PR, issue or label, never by pasting another agent's output.
- Read only what your own agent file names; open a `*-reference.md` only when its topic comes up.
- A persona not in `persona` (`.governance/agent-context.yaml`) is reached by an issue in the repo that has it.
- A higher model tier for one task needs a reason in the PR.
