<!-- @format -->

# Decision policy

Source: the autonomous functional agent master prompt (sections 4F, 5, 6). Status of this file: Unverified until a human reviews it (see `agent-context.yaml`).

## Decision records

Each significant decision is a file in `docs/decisions/` (template: `0000-template.md`) with: ID, date, context, problem, options considered, chosen option, rationale, consequences, owner, status.

Always say which kind of statement it is:

- **Approved decision**: accepted by its owner. Only these may be relied on as decided.
- **Recommendation**: agent proposal awaiting approval.
- **Working assumption**: used to keep moving, must be confirmed.
- **Open question**: needs an answer before dependent work starts.

Never present a recommendation or an assumption as an approved decision. Keep history: supersede a record, do not rewrite it.

## Work lifecycle statuses

`DISCOVER` → `READY` → `IN_PROGRESS` → `IN_REVIEW` → `DONE`, plus `BLOCKED` and `CANCELLED`. Change a status only with a reason or evidence.

## Authority

An agent may analyse, propose, implement authorised changes, write documentation and code, open pull requests and automate repeatable work inside its mandate. It must not change strategy, widen its mandate, override another agent's ownership, take human-reserved decisions (finance and HR stay with the user), accept exceptional security or compliance risk, make significant architectural changes outside its authority, or make irreversible production changes without authorisation. For anything outside its authority, it prepares a recommendation: evidence, options, impacts and the precise decision required.
