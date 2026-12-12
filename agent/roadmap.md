<!-- @format -->

# Roadmap and objectives

Status: **Unverified**. Mirrors `.agents/features.json` (harness state, last updated 2026-10-21 in that file); priorities and target dates are as recorded there, none added. Open pull requests at discovery time (2026-12-07): #277, #276, #270, #265, #252, #247, #245, #222, #219, #186, #184, #129 and several dependency bumps.

| ID          | Objective                                               | Status (per features.json) | Evidence                |
| ----------- | ------------------------------------------------------- | -------------------------- | ----------------------- |
| ci-000      | Tests green gate job; repo tests only on ready PRs      | passing                    | `.agents/features.json` |
| ci-003      | Klicksplit workflows skip cleanly without service URL   | passing                    | `.agents/features.json` |
| ci-001      | Tests green is a required check on `develop`            | blocked (service)          | `.agents/progress.md`   |
| harness-001 | Opt-in harness ships to consumers and runs here         | passing                    | `.agents/features.json` |
| release-001 | Harness released to `main` for consumers                | not_started                | `.agents/features.json` |
| harness-002 | Loop engineering skill                                  | not_started                | `.agents/features.json` |
| ci-002      | PHP tests: affected parts on draft, all on ready        | not_started                | `.agents/features.json` |
| gov-001     | Agent governance structure deployed through `ai-coding` | in_progress (this change)  | PR for this branch      |

The harness files remain the working backlog; this table links to them rather than duplicating tasks. Value, success criteria and target dates per objective: **Missing**.
