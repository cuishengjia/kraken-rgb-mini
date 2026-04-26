#!/usr/bin/env bash
# kraken-rgb-mini installer (source-tree install).
# Installs user-level binary + desktop entry, plus a system-level udev rule.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_BIN="${HOME}/.local/bin"
INSTALL_DESKTOP="${HOME}/.local/share/applications"
UDEV_DIR="/etc/udev/rules.d"

say()  { printf '\e[1;32m==>\e[0m %s\n' "$*"; }
warn() { printf '\e[1;33m!! \e[0m %s\n' "$*" >&2; }
die()  { printf '\e[1;31mERROR:\e[0m %s\n' "$*" >&2; exit 1; }

say "kraken-rgb-mini installer"

# 1. Dependency check
say "[1/5] Checking dependencies"
missing=()
for cmd in liquidctl zenity pkexec; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
done
if (( ${#missing[@]} > 0 )); then
    warn "Missing: ${missing[*]}"
    warn "Install with: sudo apt install ${missing[*]}"
    die  "Aborting until dependencies are present."
fi

# 2. User binary
say "[2/5] Installing kraken-color -> $INSTALL_BIN"
mkdir -p "$INSTALL_BIN"
install -m 0755 "$SCRIPT_DIR/bin/kraken-color" "$INSTALL_BIN/kraken-color"

# 3. Desktop entry
say "[3/5] Installing desktop entry -> $INSTALL_DESKTOP"
mkdir -p "$INSTALL_DESKTOP"
install -m 0644 "$SCRIPT_DIR/share/kraken-color.desktop" "$INSTALL_DESKTOP/kraken-color.desktop"
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$INSTALL_DESKTOP" 2>/dev/null || true
fi

# 4. udev rule (requires sudo)
say "[4/5] Installing udev rule -> $UDEV_DIR (sudo required)"
sudo install -m 0644 "$SCRIPT_DIR/udev/71-liquidctl-hidraw.rules" "$UDEV_DIR/71-liquidctl-hidraw.rules"
sudo udevadm control --reload-rules
sudo udevadm trigger --action=add --subsystem-match=hidraw

# 5. Verify
say "[5/5] Verifying"
sleep 1
if liquidctl list >/dev/null 2>&1; then
    printf '\n\e[1;32m✓ Installation complete.\e[0m\n'
    echo "  Run from terminal:  kraken-color"
    echo "  Or open the application menu and search for 'Kraken RGB'."
else
    printf '\n\e[1;33m! Installed, but liquidctl cannot access the device yet.\e[0m\n'
    echo "  Try one of:"
    echo "    - log out and log back in (uaccess requires a fresh seat session)"
    echo "    - replug the Kraken USB header inside the case"
    echo "    - reboot"
fi
