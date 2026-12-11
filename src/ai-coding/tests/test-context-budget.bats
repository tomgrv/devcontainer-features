#!/usr/bin/env bats
# Token budget for what every agent session loads. Sizes are bytes (about 4 per token); a limit that
# fails here means a prompt grew: move the new text into a *-reference.md file or raise the limit on purpose.

FEATURE_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"
P="$FEATURE_DIR/stubs/.governance/prompts"

size() { wc -c <"$1" | tr -d ' '; }

@test "core agent prompts stay under 7000 bytes" {
    for f in functional-agent chief-of-staff; do
        [ "$(size "$P/$f.md")" -le 7000 ]
    done
}

@test "always-loaded instruction files stay under 20000 bytes in total" {
    total=0
    for f in "$FEATURE_DIR"/stubs/.agents/instructions/*.instructions.md; do total=$((total + $(size "$f"))); done
    [ "$total" -le 20000 ]
}

@test "every core prompt has a reference file and points to it" {
    for f in functional-agent chief-of-staff; do
        [ -f "$P/$f-reference.md" ]
        grep -q "prompts/$f-reference.md" "$P/$f.md"
    done
}

@test "the core/reference split keeps every numbered section exactly once" {
    for pair in functional-agent:15 chief-of-staff:12; do
        f=${pair%:*}
        got=$(grep -h '^## [0-9]*\.' "$P/$f.md" "$P/$f-reference.md" | sed 's/^## \([0-9]*\)\..*/\1/' | sort -n | paste -sd' ')
        [ "$got" = "$(seq -s' ' 1 "${pair#*:}")" ]
    done
}
