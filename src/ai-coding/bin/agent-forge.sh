#!/bin/sh

### Forge operations the hub needs, for GitHub (gh) and GitLab (glab): tag, subjects, ci, blockers, attempts, issue.
### Forge: AGENT_FORGE, else the repository's `forge` in the registry, else github.
zz-dispatch $0 "$@"
