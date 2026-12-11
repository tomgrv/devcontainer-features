#!/bin/sh

### Report invocations per persona and per repository from the usage log written by agent-dispatch.
set -e

eval $(
    zz-args "Report agent invocations" $0 "$@" <<-help
	l log log Usage log (default .agents/usage.jsonl)
help
)

log=${log:-.agents/usage.jsonl}
[ -f "$log" ] || {
    zz-log w "No usage log at {U $log}"
    exit 0
}
echo "| persona | invocations | max attempt |"
echo "| --- | --- | --- |"
jq -rs 'group_by(.persona)[] | "| \(.[0].persona) | \(length) | \(map(.attempt) | max) |"' "$log"
