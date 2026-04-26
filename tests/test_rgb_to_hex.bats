#!/usr/bin/env bats
# Unit tests for rgb_to_hex() — the only pure function in kraken-color.

setup() {
    PROJECT_ROOT="$(cd "$( dirname "${BATS_TEST_FILENAME}" )/.." && pwd)"
    # shellcheck disable=SC1091
    source "$PROJECT_ROOT/bin/kraken-color"
}

@test "rgb_to_hex: 6-digit short form (#rrggbb)" {
    run rgb_to_hex "#ff0000"
    [ "$status" -eq 0 ]
    [ "$output" = "ff0000" ]
}

@test "rgb_to_hex: 16-bit-per-channel form (#rrrrggggbbbb)" {
    run rgb_to_hex "#ffff00000000"
    [ "$status" -eq 0 ]
    [ "$output" = "ff0000" ]
}

@test "rgb_to_hex: rgb() functional form with spaces" {
    run rgb_to_hex "rgb(255, 0, 0)"
    [ "$status" -eq 0 ]
    [ "$output" = "ff0000" ]
}

@test "rgb_to_hex: rgb() functional form without spaces" {
    run rgb_to_hex "rgb(128,64,32)"
    [ "$status" -eq 0 ]
    [ "$output" = "804020" ]
}

@test "rgb_to_hex: uppercase normalized to lowercase (short form)" {
    run rgb_to_hex "#FF00AA"
    [ "$status" -eq 0 ]
    [ "$output" = "ff00aa" ]
}

@test "rgb_to_hex: uppercase normalized in 16-bit form" {
    run rgb_to_hex "#FFFF0000AAAA"
    [ "$status" -eq 0 ]
    [ "$output" = "ff00aa" ]
}

@test "rgb_to_hex: pure black boundary" {
    run rgb_to_hex "#000000"
    [ "$status" -eq 0 ]
    [ "$output" = "000000" ]
}

@test "rgb_to_hex: pure white boundary" {
    run rgb_to_hex "#ffffff"
    [ "$status" -eq 0 ]
    [ "$output" = "ffffff" ]
}

@test "rgb_to_hex: rgb(0,0,0) boundary" {
    run rgb_to_hex "rgb(0, 0, 0)"
    [ "$status" -eq 0 ]
    [ "$output" = "000000" ]
}

@test "rgb_to_hex: rgb(255,255,255) boundary" {
    run rgb_to_hex "rgb(255, 255, 255)"
    [ "$status" -eq 0 ]
    [ "$output" = "ffffff" ]
}

@test "rgb_to_hex: rejects input missing leading #" {
    run rgb_to_hex "ff0000"
    [ "$status" -ne 0 ]
}

@test "rgb_to_hex: rejects wrong-length hex" {
    run rgb_to_hex "#ff00"
    [ "$status" -ne 0 ]
}

@test "rgb_to_hex: rejects non-hex characters" {
    run rgb_to_hex "#zzzzzz"
    [ "$status" -ne 0 ]
}

@test "rgb_to_hex: rejects garbage" {
    run rgb_to_hex "not a color"
    [ "$status" -ne 0 ]
}

@test "rgb_to_hex: rejects empty string" {
    run rgb_to_hex ""
    [ "$status" -ne 0 ]
}
