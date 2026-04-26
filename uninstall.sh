#!/usr/bin/env bash
# kraken-rgb-mini uninstaller — undoes everything install.sh did.
set -euo pipefail

INSTALL_BIN="${HOME}/.local/bin"
INSTALL_DESKTOP="${HOME}/.local/share/applications"
UDEV_DIR="/etc/udev/rules.d"

say() { printf '\e[1;32m==>\e[0m %s\n' "$*"; }

say "kraken-rgb-mini uninstaller"

rm -fv "$INSTALL_BIN/kraken-color"
rm -fv "$INSTALL_DESKTOP/kraken-color.desktop"
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$INSTALL_DESKTOP" 2>/dev/null || true
fi

if [[ -f "$UDEV_DIR/71-liquidctl-hidraw.rules" ]]; then
    say "Removing udev rule (sudo required)"
    sudo rm -fv "$UDEV_DIR/71-liquidctl-hidraw.rules"
    sudo udevadm control --reload-rules
fi

# Stale runtime artifact
rm -fv "${XDG_RUNTIME_DIR:-/tmp}/kraken-rgb-mini.err" 2>/dev/null || true

printf '\n\e[1;32m✓ Uninstalled.\e[0m\n'
