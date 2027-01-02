#!/usr/bin/env bats
# @format

# "!!=x!!" forces a stub value. Unquoted, YAML reads `!!` as a tag and the value
# is silently not forced; split over lines, the first copy keeps the markers.
@test "every !!= marker in a stub is quoted and on one line" {
    cd "$BATS_TEST_DIRNAME/.."
    run sh -c "grep -rn '!!=' stubs src/*/stubs* | grep -vE '\"!!=.*!!\"|'\\''!!=.*!!'\\'''"
    [ "$status" -ne 0 ] || { echo "$output"; return 1; }
}
