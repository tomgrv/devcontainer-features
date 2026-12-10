#!/bin/sh

### Persist the repoType option (devcontainer env REPOTYPE: harness | functional)
### next to the installed stubs; configure-repotype.sh reads it at postCreate,
### when the option env is gone. Re-running install overwrites it.
eval $(
    zz-context "$@"
)

### feature-install does not copy seeds*/ yet: bridge it here.
feature-variant -i -s "$source" -t "$target" ai-coding

type=${REPOTYPE:-functional}
case "$type" in
harness | functional) ;;
*)
    zz-log e "Unknown repoType {B $type}, expected {B harness} or {B functional}"
    exit 1
    ;;
esac

echo "$type" >"$target/repo-type" && zz-log s "Repository type is {Purple $type}"
