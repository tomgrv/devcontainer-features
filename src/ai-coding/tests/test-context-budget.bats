#!/usr/bin/env bats
# Token budget for what every agent session loads. Sizes are bytes (about 4 per token); a limit that
# fails here means a prompt grew: move the new text into a *-reference.md file or raise the limit on purpose.

FEATURE_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"
P="$FEATURE_DIR/stubs/.governance/prompts"

size() { wc -c <"$1" | tr -d ' '; }

@test "each core prompt is at most 55% of its core plus reference text" {
    for f in engineer chief-of-staff; do
        [ -f "$P/$f.md" ] || f=engineer
        core=$(size "$P/$f.md") ref=$(size "$P/$f-reference.md")
        [ $((core * 100)) -le $(((core + ref) * 55)) ]
    done
}

@test "always-loaded text is at most 60% of all agent context, so new text goes on demand" {
    always=0 ondemand=0
    for f in "$P"/*.md; do
        case "$f" in *-reference.md) ondemand=$((ondemand + $(size "$f"))) ;; *) always=$((always + $(size "$f"))) ;; esac
    done
    for f in "$FEATURE_DIR"/stubs/.agents/instructions/*.instructions.md; do always=$((always + $(size "$f"))); done
    for f in "$FEATURE_DIR"/stubs/.governance/*.md; do ondemand=$((ondemand + $(size "$f"))); done
    [ $((always * 100)) -le $(((always + ondemand) * 60)) ]
}

@test "every core prompt has a reference file and points to it" {
    for f in engineer chief-of-staff; do
        [ -f "$P/$f-reference.md" ]
        grep -q "prompts/$f-reference.md" "$P/$f.md"
    done
}

@test "the core/reference split keeps every numbered section exactly once" {
    for pair in engineer:15 chief-of-staff:12; do
        f=${pair%:*}
        got=$(grep -h '^## [0-9]*\.' "$P/$f.md" "$P/$f-reference.md" | sed 's/^## \([0-9]*\)\..*/\1/' | sort -n | paste -sd' ')
        [ "$got" = "$(seq -s' ' 1 "${pair#*:}")" ]
    done
}
