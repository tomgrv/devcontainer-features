#!/bin/sh

### Pick the managed repository for a piece of work from the registry `keywords` of each repo.
### Exactly one repository matching: print it. None or several: print the candidates and exit 2 (escalate to the owner).
set -e

eval $(
    zz-args "Route work to a managed repository by keyword" $0 "$@" <<-help
	r registry registry Registry file (default .governance/registry.yaml)
	+ text     text     Description of the work
help
)

registry=${registry:-.governance/registry.yaml}
[ -f "$registry" ] || {
    zz-log e "No registry at {U $registry}"
    exit 1
}
text=$(printf '%s' "$text" | tr '[:upper:]' '[:lower:]')

matches=
for r in $(yq '.repositories[] | select(.status != "retired") | .repo' "$registry"); do
    for k in $(R=$r yq '.repositories[] | select(.repo == strenv(R)) | .keywords // [] | .[]' "$registry" | tr ' ' '_'); do
        k=$(printf '%s' "$k" | tr '_' ' ' | tr '[:upper:]' '[:lower:]')
        case "$text" in
        *"$k"*)
            matches="$matches $r"
            break
            ;;
        esac
    done
done
matches=$(printf '%s\n' $matches | grep . || true)
n=$(printf '%s\n' "$matches" | grep -c . || true)
if [ "$n" -eq 1 ]; then
    echo "$matches"
else
    printf '%s\n' "$matches"
    exit 2
fi
