#!/bin/sh

### Deploy the repo-type specific structure and agents (config/types/common +
### config/types/<type>) into the repository, and record the type in the
### context manifest. Seeds are copy-if-absent: once deployed, the repo owns
### them (humans and agents edit them), so a re-run never overwrites.
### Type: $REPOTYPE, else the value install-repotype.sh persisted, else functional.
repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$repo_root" || exit 0

source=${source:-/usr/local/share/ai-coding}
type=${REPOTYPE:-$(cat "$source/repo-type" 2>/dev/null)}
type=${type:-functional}
case "$type" in
harness | functional) ;;
*)
    zz-log e "Unknown repoType {B $type}, expected {B harness} or {B functional}"
    exit 1
    ;;
esac

zz-log i "Deploying {Purple $type} repository structure..."
for layer in common "$type"; do
    dir="$source/config/types/$layer"
    [ -d "$dir" ] || continue
    (cd "$dir" && find . -type f | sed 's|^\./||') | while read -r file; do
        [ -e "$file" ] && continue
        mkdir -p "$(dirname "$file")" && cp -p "$dir/$file" "$file" && zz-log - "Seeded {U $file}"
    done
done

### Record the type and the type's documents in the manifest (never touches review fields).
manifest=.governance/agent-context.yaml
[ -f "$manifest" ] || exit 0
if ! yq --version 2>&1 | grep -q mikefarah; then
    zz-log w "mikefarah/yq missing: set {B repo_type: $type} in {U $manifest} by hand"
    exit 0
fi

previous=$(yq '.repo_type // ""' "$manifest")
[ -z "$previous" ] || [ "$previous" = "$type" ] || zz-log w "Repository type changes {B $previous} -> {B $type}: remove the old type's agent and instruction files by hand"
T=$type yq -i '.repo_type = strenv(T)' "$manifest"

docs=".governance/improvement-policy.md:unverified agent/learnings.md:unverified"
[ "$type" = harness ] && docs="$docs .governance/registry.yaml:missing .governance/priorities.md:missing"
for entry in $docs; do
    P=${entry%:*} S=${entry#*:} yq -i '.documents += (if ([.documents[].path] | contains([strenv(P)])) then [] else [{"path": strenv(P), "status": strenv(S), "last_reviewed": null, "reviewed_by": null}] end)' "$manifest"
done
