#!/bin/sh

### Contents of the repository's .governance/agent-context.yaml (default branch).
. agent-forge-env "$1"
case "$FORGE" in
gitlab) glab api "projects/$PROJECT/repository/files/.governance%2Fagent-context.yaml/raw?ref=HEAD" 2>/dev/null ;;
*) gh api "repos/$1/contents/.governance/agent-context.yaml" --jq .content 2>/dev/null | base64 -d 2>/dev/null ;;
esac
exit 0
