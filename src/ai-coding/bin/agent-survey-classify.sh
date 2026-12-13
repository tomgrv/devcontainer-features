#!/bin/sh

### Verdict for one repository's unreleased batch. Reads commit subjects on stdin (one per line),
### takes the CI state of develop (success | failure | pending) and the number of open blockers.
### Prints READY, or WAIT: <first failing rule>. Pure and deterministic: no network, no model.
set -e

eval $(
    zz-args "Classify an unreleased commit batch" $0 "$@" <<-help
	c ci       ci       CI state of develop: success, failure or pending
	b blockers blockers Number of open blocker issues
help
)

subjects=$(cat)
ci=${ci:-pending}
blockers=${blockers:-0}

if [ -z "$subjects" ]; then
    echo "WAIT: no unreleased commits"
    exit 0
fi
if echo "$subjects" | grep -qvE '^(feat|fix|perf|docs|chore|refactor|test|build|ci|style|revert)(\([^)]+\))?!?: '; then
    echo "WAIT: a commit is not Conventional Commits"
    exit 0
fi
if echo "$subjects" | grep -qiE '^(wip|fixup!|squash!)|(^|[^a-z])wip([^a-z]|$)'; then
    echo "WAIT: wip, fixup or squash commit present"
    exit 0
fi
if ! echo "$subjects" | grep -qE '^(feat|fix|perf)(\([^)]+\))?!?: '; then
    echo "WAIT: only docs or chore changes"
    exit 0
fi
# a revert of something in the same batch means the batch is not settled
if echo "$subjects" | grep -q '^revert'; then
    echo "WAIT: revert in the batch"
    exit 0
fi
[ "$ci" = success ] || {
    echo "WAIT: CI on develop is $ci"
    exit 0
}
[ "$blockers" -eq 0 ] || {
    echo "WAIT: $blockers open blocker issue(s)"
    exit 0
}
echo READY
