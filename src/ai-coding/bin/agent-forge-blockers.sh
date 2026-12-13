#!/bin/sh

### Number of open issues labelled 05 blocker.
. agent-forge-env "$1"
case "$FORGE" in
gitlab) glab api "projects/$PROJECT/issues?labels=05%20blocker&state=opened&per_page=100" 2>/dev/null | jq length ;;
*) gh api "repos/$1/issues?labels=05%20blocker&state=open&per_page=100" --jq length 2>/dev/null ;;
esac || echo 0
