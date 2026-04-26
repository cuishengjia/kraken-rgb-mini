# How it works

## Architecture

```
User
 ↓
Application menu (kraken-color.desktop)
 ↓
~/.local/bin/kraken-color   <-- this script (Bash + Zenity, ~150 lines)
 ↓
liquidctl (Python CLI)
 ↓
/dev/hidraw* (kernel HID interface)
 ↓
NZXT Kraken pump firmware
 ↓
LED ring + Logo
```

The script itself is intentionally tiny. All the hard work — USB protocol, device identification, command encoding, mode-specific byte layouts — is delegated to `liquidctl`. We just provide:

1. A **GUI** wrapper (4 Zenity dialogs).
2. A **udev rule** that grants the active user access to the right `/dev/hidraw*` node.
3. A **firmware-bug workaround** for the broken `sync` channel.
4. A **graceful fallback** to `pkexec` (graphical sudo) if udev hasn't been applied yet.

## The `sync` channel workaround

NZXT Kraken X gen2 advertises three lighting "channels":

- `ring` — the 8 LEDs in the outer ring around the pump head.
- `logo` — the central NZXT logo LED.
- `sync` — both, kept in sync.

On firmware 6.x, the `sync` channel **accepts the command and returns success exit code**, but the device firmware silently discards it. Calling `liquidctl set sync color fixed ff0000` does nothing visible to the LED. liquidctl reports no error because at the USB layer the write succeeded.

**Workaround:** when the user picks `sync` in the GUI, the script internally issues two commands — one to `ring` and one to `logo` — with identical parameters. The visual effect is identical to a working `sync` would produce.

This is implemented in Step 5 of `bin/kraken-color`:

```bash
case "$channel" in
    sync) targets=(ring logo) ;;
    *)    targets=("$channel") ;;
esac

for ch in "${targets[@]}"; do
    run_liquidctl set "$ch" color "$mode" "${colors[@]}" "${speed_args[@]}"
done
```

We could file an upstream bug with NZXT about the firmware behavior, but realistically: NZXT has stopped shipping firmware updates for the X gen2 (the line is EOL), so the workaround is permanent.

## The udev gap

The Debian package of `liquidctl` ships udev rules at `/usr/lib/udev/rules.d/71-liquidctl.rules`. Look for the entry for `1e71:170e`:

```
SUBSYSTEMS=="usb", ATTRS{idVendor}=="1e71", ATTRS{idProduct}=="170e", TAG+="uaccess"
```

This grants the active local user access to the **USB device node** (`/dev/bus/usb/...`) — but Kraken X gen2 communicates via **HID**, not raw USB. liquidctl opens `/dev/hidraw*` to talk to the pump.

The bundled rule does not cover hidraw devices. The file even contains a comment acknowledging this:

```
# Note that this will not change the mode of `/dev/hidraw*` devices that have
```

Our supplemental rule fills the gap:

```
KERNEL=="hidraw*", SUBSYSTEMS=="usb", ATTRS{idVendor}=="1e71", ATTRS{idProduct}=="170e", TAG+="uaccess"
```

We're tracking [an upstream PR to liquidctl](https://github.com/liquidctl/liquidctl/issues) to add this rule to their bundled rules — once accepted and shipped in a Debian package update, our supplemental rule becomes redundant and can be removed.

## The `pkexec` fallback

If the udev rule isn't yet applied (e.g. fresh install before logout/login, or running on a system that didn't pick up the rule), the script:

1. Tries `liquidctl set ...` directly.
2. Captures stderr to a file.
3. Greps for "insufficient permissions" / "could not open".
4. If matched, retries the **same command** wrapped in `pkexec` (graphical sudo).
5. The user gets a polkit password prompt instead of a silent failure.

This is degraded UX (one password prompt per color change) but at least the tool keeps working until the udev rule kicks in.
