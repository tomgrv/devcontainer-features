#!/bin/sh

### Refresh `personas` and `last_synced` of each registry entry from the repository's own
### .governance/agent-context.yaml, which stays the single source of truth. Sync time is not a review date.
set -e

eval $(
    zz-args "Sync the registry from the managed repositories' manifests" $0 "$@" <<-help
	r registry registry Registry file (default .governance/registry.yaml)
help
)

registry=${registry:-.governance/registry.yaml}
[ -f "$registry" ] || {
    zz-log e "No registry at {U $registry}"
    exit 1
}
now=$(date -u +%Y-%m-%dT%H:%M:%SZ)

for r in $(yq '.repositories[].repo' "$registry"); do
    manifest=$(gh api "repos/$r/contents/.governance/agent-context.yaml" --jq .content 2>/dev/null | base64 -d 2>/dev/null || true)
    persona=$(printf '%s\n' "$manifest" | yq '.persona // ""' 2>/dev/null || true)
    if [ -z "$persona" ]; then
        zz-log w "{B $r}: no persona in its manifest, entry left unchanged"
        continue
    fi

    R=$r PERSONAS="$persona" NOW=$now yq -i '(.repositories[] | select(.repo == strenv(R))) |= (.personas = (strenv(PERSONAS) | split(",")) | .last_synced = strenv(NOW))' "$registry"
    zz-log i "{B $r}: personas {B $persona}"
done
