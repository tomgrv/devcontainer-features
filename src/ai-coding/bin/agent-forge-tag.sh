#!/bin/sh

### Last release tag of a repository (empty when none).
. agent-forge-env "$1"
case "$FORGE" in
gitlab) glab api "projects/$PROJECT/releases?per_page=1" 2>/dev/null | jq -r '.[0].tag_name // empty' ;;
*) gh api "repos/$1/releases/latest" --jq .tag_name 2>/dev/null ;;
esac
exit 0
