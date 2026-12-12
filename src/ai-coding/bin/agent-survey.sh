#!/bin/sh

### Release survey over the registry: for each managed repository (not retired) print last tag, unreleased
### commit count, CI on develop and the verdict from agent-survey-classify. Read-only; needs gh or glab (agent-forge), jq, mikefarah yq.
set -e

eval $(
    zz-args "Survey managed repositories for a coherent release batch" $0 "$@" <<-help
	r registry registry Registry file (default .governance/registry.yaml)
help
)

registry=${registry:-.governance/registry.yaml}
[ -f "$registry" ] || {
    zz-log e "No registry at {U $registry}"
    exit 1
}

printf '| repo | last tag | unreleased | CI | verdict |\n| --- | --- | --- | --- | --- |\n'
for r in $(yq '.repositories[] | select(.status != "retired") | .repo' "$registry"); do
    tag=$(agent-forge-tag "$r")
    subjects=$(agent-forge-subjects "$r" "$tag")
    ci=$(agent-forge-ci "$r")
    blockers=$(agent-forge-blockers "$r")
    verdict=$(printf '%s\n' "$subjects" | grep . | agent-survey-classify -c "$ci" -b "$blockers" || true)
    [ -n "$subjects" ] || verdict="WAIT: no unreleased commits"
    count=$(printf '%s\n' "$subjects" | grep -c . || true)
    printf '| %s | %s | %s | %s | %s |\n' "$r" "${tag:--}" "$count" "$ci" "$verdict"
done
