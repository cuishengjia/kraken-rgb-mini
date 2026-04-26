#!/usr/bin/env bats
# Tests for resolve_targets() — the channel-dispatch workaround that
# hides the broken 'sync' channel on Kraken X gen2 firmware 6.x.

setup() {
    PROJECT_ROOT="$(cd "$( dirname "${BATS_TEST_FILENAME}" )/.." && pwd)"
    # shellcheck disable=SC1091
    source "$PROJECT_ROOT/bin/kraken-color"
}

@test "resolve_targets: sync expands to ring + logo (newline separated)" {
    run resolve_targets "sync"
    [ "$status" -eq 0 ]
    expected=$'ring\nlogo'
    [ "$output" = "$expected" ]
}

@test "resolve_targets: ring stays as ring" {
    run resolve_targets "ring"
    [ "$status" -eq 0 ]
    [ "$output" = "ring" ]
}

@test "resolve_targets: logo stays as logo" {
    run resolve_targets "logo"
    [ "$status" -eq 0 ]
    [ "$output" = "logo" ]
}

@test "resolve_targets: unknown channel passes through unchanged (defensive)" {
    run resolve_targets "external"
    [ "$status" -eq 0 ]
    [ "$output" = "external" ]
}

@test "resolve_targets: sync output round-trips through mapfile correctly" {
    local -a targets
    mapfile -t targets < <(resolve_targets "sync")
    [ "${#targets[@]}" -eq 2 ]
    [ "${targets[0]}" = "ring" ]
    [ "${targets[1]}" = "logo" ]
}

@test "resolve_targets: ring round-trips through mapfile as single entry" {
    local -a targets
    mapfile -t targets < <(resolve_targets "ring")
    [ "${#targets[@]}" -eq 1 ]
    [ "${targets[0]}" = "ring" ]
}
