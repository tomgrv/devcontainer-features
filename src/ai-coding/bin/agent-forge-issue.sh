#!/bin/sh

### Create the cross-agent issue ($2 title, $3 body file) and print its URL.
. agent-forge-env "$1"
case "$FORGE" in
gitlab) glab api -X POST "projects/$PROJECT/issues" -f "title=$2" -f "labels=40 cross-agent" -F "description=@$3" | jq -r .web_url ;;
*) gh issue create -R "$1" --title "$2" --label "40 cross-agent" --body-file "$3" ;;
esac
