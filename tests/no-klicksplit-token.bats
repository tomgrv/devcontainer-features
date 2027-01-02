#!/usr/bin/env bats
# @format

# The Klicksplit app token was retired (2026-12-30): no workflow, deployed
# stub or seed may read it, or the removed workflows come back on the next sync.

@test "no workflow or stub references the Klicksplit token" {
  run grep -rIl -i klicksplit "${BATS_TEST_DIRNAME}/../.github/workflows" "${BATS_TEST_DIRNAME}"/../src/*/stubs*/.github "${BATS_TEST_DIRNAME}"/../src/*/seeds*/.github "${BATS_TEST_DIRNAME}/../stubs"
  [ -z "$output" ]
}
