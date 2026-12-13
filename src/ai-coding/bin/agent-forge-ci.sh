#!/bin/sh

### CI state of develop: success, failure or pending.
. agent-forge-env "$1"
case "$FORGE" in
gitlab)
    s=$(glab api "projects/$PROJECT/pipelines?ref=develop&per_page=1" 2>/dev/null | jq -r '.[0].status // "none"')
    case "$s" in success) echo success ;; failed | canceled) echo failure ;; *) echo pending ;; esac
    ;;
*)
    gh api "repos/$1/commits/develop/check-runs" --jq 'if (.check_runs | length) == 0 then "pending" elif ([.check_runs[] | select(.status != "completed")] | length) > 0 then "pending" elif ([.check_runs[] | select(.conclusion == "failure" or .conclusion == "cancelled" or .conclusion == "timed_out")] | length) > 0 then "failure" else "success" end' 2>/dev/null || echo pending
    ;;
esac
