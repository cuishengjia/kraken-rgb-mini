#!/usr/bin/env bats
# Tests for run_liquidctl() — the wrapper that retries via pkexec on
# permission errors. Uses PATH-stubbed binaries so the real liquidctl
# and pkexec are never invoked.

setup() {
    PROJECT_ROOT="$(cd "$( dirname "${BATS_TEST_FILENAME}" )/.." && pwd)"
    TEST_TMP="$(mktemp -d)"
    export TEST_TMP
    export XDG_RUNTIME_DIR="$TEST_TMP"
    export STUB_BIN="$TEST_TMP/bin"
    mkdir -p "$STUB_BIN"
    export PATH="$STUB_BIN:$PATH"
    export CALL_LOG="$TEST_TMP/calls.log"
    : > "$CALL_LOG"
    # shellcheck disable=SC1091
    source "$PROJECT_ROOT/bin/kraken-color"
}

teardown() {
    rm -rf "$TEST_TMP"
}

_stub_liquidctl_ok() {
    cat > "$STUB_BIN/liquidctl" <<STUB
#!/bin/sh
echo "liquidctl \$*" >> "$CALL_LOG"
exit 0
STUB
    chmod +x "$STUB_BIN/liquidctl"
}

_stub_liquidctl_perm_denied() {
    cat > "$STUB_BIN/liquidctl" <<STUB
#!/bin/sh
echo "liquidctl \$*" >> "$CALL_LOG"
echo "ERROR: NZXT Kraken X (X42, X52, X62 or X72): could not open, possibly due to insufficient permissions" >&2
exit 1
STUB
    chmod +x "$STUB_BIN/liquidctl"
}

_stub_pkexec_ok() {
    cat > "$STUB_BIN/pkexec" <<STUB
#!/bin/sh
echo "pkexec \$*" >> "$CALL_LOG"
exit 0
STUB
    chmod +x "$STUB_BIN/pkexec"
}

@test "run_liquidctl: success path does not invoke pkexec" {
    _stub_liquidctl_ok
    _stub_pkexec_ok
    run run_liquidctl set ring color fixed ff0000
    [ "$status" -eq 0 ]
    grep -q "^liquidctl set ring color fixed ff0000$" "$CALL_LOG"
    ! grep -q "^pkexec " "$CALL_LOG"
}

@test "run_liquidctl: permission error triggers pkexec retry with same args" {
    _stub_liquidctl_perm_denied
    _stub_pkexec_ok
    run run_liquidctl set ring color fixed ff0000
    [ "$status" -eq 0 ]
    grep -q "^liquidctl set ring color fixed ff0000$" "$CALL_LOG"
    grep -q "^pkexec liquidctl set ring color fixed ff0000$" "$CALL_LOG"
}
