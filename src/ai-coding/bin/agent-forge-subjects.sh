#!/bin/sh

### Commit subjects on develop since a tag ($2; the latest 100 when empty).
. agent-forge-env "$1"
case "$FORGE" in
gitlab)
    if [ -n "$2" ]; then
        glab api "projects/$PROJECT/repository/compare?from=$2&to=develop" 2>/dev/null | jq -r '.commits[].title'
    else
        glab api "projects/$PROJECT/repository/commits?ref_name=develop&per_page=100" 2>/dev/null | jq -r '.[].title'
    fi
    ;;
*)
    if [ -n "$2" ]; then
        gh api "repos/$1/compare/$2...develop" --jq '.commits[].commit.message | split("\n")[0]' 2>/dev/null
    else
        gh api "repos/$1/commits?sha=develop&per_page=100" --jq '.[].commit.message | split("\n")[0]' 2>/dev/null
    fi
    ;;
esac
exit 0
