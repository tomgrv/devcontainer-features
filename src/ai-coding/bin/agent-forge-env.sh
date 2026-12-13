#!/bin/sh

### Sourced by the agent-forge-* scripts: sets FORGE and PROJECT (URL-encoded path for GitLab) for $1 = owner/name.
repo=$1
FORGE=${AGENT_FORGE:-}
if [ -z "$FORGE" ] && [ -f "${AGENT_REGISTRY:-.governance/registry.yaml}" ]; then
    FORGE=$(R=$repo yq '.repositories[] | select(.repo == strenv(R)) | .forge // ""' "${AGENT_REGISTRY:-.governance/registry.yaml}" 2>/dev/null | head -n 1)
fi
FORGE=${FORGE:-github}
PROJECT=$(printf '%s' "$repo" | sed 's#/#%2F#g')
