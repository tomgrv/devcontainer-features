#!/bin/sh

### Open the one issue that starts a persona in a managed repository (`@claude act as the <persona>`),
### with a loop cap per task key and an invocation log. Escalate to the owner when the cap is reached.
set -e

eval $(
    zz-args "Dispatch work to a persona in a managed repository" $0 "$@" <<-help
	r repo    repo    Target repository (owner/name)
	p persona persona Persona that takes the issue (default engineer)
	t title   title   Issue title
	b body    body    File with the issue body
	k key     key     Task key shared by every attempt at the same work
	m max     max     Maximum attempts per key (default 3)
	l log     log     Usage log (default .agents/usage.jsonl)
help
)

persona=${persona:-engineer}
max=${max:-3}
log=${log:-.agents/usage.jsonl}
[ -n "$repo" ] && [ -n "$title" ] && [ -n "$key" ] || {
    zz-log e "Need {B -r repo}, {B -t title} and {B -k key}"
    exit 1
}

attempts=$(gh issue list -R "$repo" --state all --search "\"agent-task: $key\" in:body" --json number --jq length 2>/dev/null || echo 0)
if [ "$attempts" -ge "$max" ]; then
    zz-log e "Task {B $key} already has $attempts attempts (cap $max): escalate to the owner"
    exit 3
fi

attempt=$((attempts + 1))
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
{
    echo "@claude act as the $persona (.claude/agents/$persona.md) on this issue."
    echo
    [ -z "$body" ] || cat "$body"
    echo
    echo "<!-- agent-task: $key attempt: $attempt -->"
} >"$tmp"

url=$(gh issue create -R "$repo" --title "$title" --label cross-agent --body-file "$tmp")
mkdir -p "$(dirname "$log")"
printf '{"ts":"%s","repo":"%s","persona":"%s","key":"%s","attempt":%s,"issue":"%s"}\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$repo" "$persona" "$key" "$attempt" "$url" >>"$log"
echo "$url"
