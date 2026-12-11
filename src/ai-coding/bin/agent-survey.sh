#!/bin/sh

### Release survey over the registry: for each managed repository (not retired) print last tag, unreleased
### commit count, CI on develop and the verdict from agent-survey-classify. Read-only; needs gh, jq, mikefarah yq.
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
    tag=$(gh api "repos/$r/releases/latest" --jq .tag_name 2>/dev/null || true)
    if [ -n "$tag" ]; then
        subjects=$(gh api "repos/$r/compare/$tag...develop" --jq '.commits[].commit.message | split("\n")[0]' 2>/dev/null || true)
    else
        subjects=$(gh api "repos/$r/commits?sha=develop&per_page=100" --jq '.[].commit.message | split("\n")[0]' 2>/dev/null || true)
    fi
    ci=$(gh api "repos/$r/commits/develop/check-runs" --jq 'if (.check_runs | length) == 0 then "pending" elif ([.check_runs[] | select(.status != "completed")] | length) > 0 then "pending" elif ([.check_runs[] | select(.conclusion == "failure" or .conclusion == "cancelled" or .conclusion == "timed_out")] | length) > 0 then "failure" else "success" end' 2>/dev/null || echo pending)
    blockers=$(gh api "repos/$r/issues?labels=blocker&state=open&per_page=100" --jq length 2>/dev/null || echo 0)
    verdict=$(printf '%s\n' "$subjects" | grep . | agent-survey-classify -c "$ci" -b "$blockers" || true)
    [ -n "$subjects" ] || verdict="WAIT: no unreleased commits"
    count=$(printf '%s\n' "$subjects" | grep -c . || true)
    printf '| %s | %s | %s | %s | %s |\n' "$r" "${tag:--}" "$count" "$ci" "$verdict"
done
