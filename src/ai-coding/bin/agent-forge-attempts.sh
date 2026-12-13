#!/bin/sh

### Number of issues already carrying the task marker `agent-task: <key>` ($2).
. agent-forge-env "$1"
case "$FORGE" in
gitlab) glab api "projects/$PROJECT/issues?search=agent-task%3A%20$2&in=description&state=all&per_page=100" 2>/dev/null | jq length ;;
*) gh issue list -R "$1" --state all --search "\"agent-task: $2\" in:body" --json number --jq length 2>/dev/null ;;
esac || echo 0
