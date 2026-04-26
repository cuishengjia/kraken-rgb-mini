#!/bin/sh
# Reload udev rules and refresh desktop database after .deb install.
set -e
if [ -d /run/udev ]; then
    udevadm control --reload-rules >/dev/null 2>&1 || true
    udevadm trigger --action=add --subsystem-match=hidraw >/dev/null 2>&1 || true
fi
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database -q /usr/share/applications/ 2>/dev/null || true
fi
exit 0
