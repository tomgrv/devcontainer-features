#!/bin/sh

### Record the personas (the variants feature-install saved) and their documents in the context
### manifest. The seeds-<persona>/ files themselves are deployed by feature-configure.
repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$repo_root" || exit 0

source=${source:-/usr/local/share/ai-coding}
personas=$(cat "$source/variant" 2>/dev/null)
personas=${personas:-engineer}
for p in $(echo "$personas" | tr ',' ' '); do
    if [ ! -d "$source/seeds-$p" ] && [ ! -d "$source/stubs-$p" ]; then
        zz-log e "Unknown persona {B $p}, expected one of: $(cd "$source" && ls -d seeds-* stubs-* 2>/dev/null | sed 's/^[a-z]*-//' | sort -u | paste -sd' ')"
        exit 1
    fi
done

### Never touches review fields.
manifest=.governance/agent-context.yaml
[ -f "$manifest" ] || exit 0
if ! yq --version 2>&1 | grep -q mikefarah; then
    zz-log w "mikefarah/yq missing: set {B persona: $personas} in {U $manifest} by hand"
    exit 0
fi

previous=$(yq '.persona // ""' "$manifest")
[ -z "$previous" ] || [ "$previous" = "$personas" ] || zz-log w "Persona changes {B $previous} -> {B $personas}: remove the old persona's agent and instruction files by hand"
T=$personas yq -i '.persona = strenv(T)' "$manifest"

docs=".governance/improvement-policy.md:unverified agent/learnings.md:unverified"
case ",$personas," in *,chief-of-staff,*) docs="$docs .governance/registry.yaml:missing .governance/priorities.md:missing" ;; esac
for entry in $docs; do
    P=${entry%:*} S=${entry#*:} yq -i '.documents += (if ([.documents[].path] | contains([strenv(P)])) then [] else [{"path": strenv(P), "status": strenv(S), "last_reviewed": null, "reviewed_by": null}] end)' "$manifest"
done

### Regenerate the other tools' persona files (Copilot agents, AGENTS.md index) from .claude/agents/.
command -v persona-sync >/dev/null 2>&1 && persona-sync || true
