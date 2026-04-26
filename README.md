# kraken-rgb-mini

> A small Linux GUI for changing the RGB lighting on the **NZXT Kraken X** second-generation pump (`X42 / X52 / X62 / X72`).

[![Lint](https://github.com/cuishengjia/kraken-rgb-mini/actions/workflows/lint.yml/badge.svg)](https://github.com/cuishengjia/kraken-rgb-mini/actions/workflows/lint.yml)
[![Release](https://img.shields.io/github/v/release/cuishengjia/kraken-rgb-mini)](https://github.com/cuishengjia/kraken-rgb-mini/releases)
[![License: GPL-3.0-or-later](https://img.shields.io/badge/License-GPL--3.0--or--later-blue.svg)](LICENSE)

[简体中文](./README.zh-CN.md)

## What it is

A ~150-line Bash script that wraps [`liquidctl`](https://github.com/liquidctl/liquidctl) with a Zenity dialog flow. It lets you pick **channel → mode → color(s) → animation speed** through native GTK pickers — no terminal, no remembering hex codes.

## Why this exists

NZXT's official **CAM** software is Windows-only. The closest Linux GUI was [GKraken](https://gitlab.com/leinardi/gkraken), but it's been unmaintained since 2022 and removed from Flathub. [CoolerControl](https://gitlab.com/coolercontrol/coolercontrol) is the modern Kraken tool, but its GUI does **not** expose RGB controls for the X gen2 family.

This project fills that one specific gap. It also bundles:

- A **udev rule** (`71-liquidctl-hidraw.rules`) that fixes a missing-permission issue in the upstream `liquidctl` Debian package — without it, non-root users get `could not open` errors.
- A workaround for a **firmware bug** in Kraken X gen2 firmware 6.x where the `sync` lighting channel silently no-ops (see [docs/how-it-works.md](docs/how-it-works.md)).

## Compatibility

✅ **Tested by maintainer:**
- NZXT Kraken X42 / X52 / X62 / X72 (USB id `1e71:170e`), firmware 6.2
- Linux Mint 22.3 (Ubuntu 24.04 base), kernel 6.17, Cinnamon DE
- Builds and installs cleanly in a fresh `ubuntu:24.04` container

❓ **May work, untested — reports welcome:**
- Other firmware versions of the same family
- Other DEs (GNOME / KDE / XFCE) — Zenity is GTK and works under all major DEs
- Debian / Pop!\_OS / Elementary / other Ubuntu derivatives

❌ **Will not work:**
- Kraken Z series (with LCD screen) — use [CoolerControl](https://gitlab.com/coolercontrol/coolercontrol)
- Kraken X first-gen (`1e71:1714`) — Asetek-based, different protocol entirely

See the [full matrix](docs/compatibility.md).

## Install

### Option A — `.deb` package (Ubuntu / Debian / Mint, recommended)

Grab the latest `.deb` from [Releases](https://github.com/cuishengjia/kraken-rgb-mini/releases) and install it:

```bash
sudo apt install ./kraken-rgb-mini_*.deb
```

This system-wide install lays down:

| Path | Purpose |
|---|---|
| `/usr/bin/kraken-color` | Executable (in everyone's `$PATH`) |
| `/usr/share/applications/kraken-color.desktop` | App-menu entry |
| `/usr/lib/udev/rules.d/71-liquidctl-hidraw.rules` | Hidraw permission rule |
| `/usr/share/doc/kraken-rgb-mini/copyright` | GPL-3.0 license |

Dependencies (`liquidctl`, `zenity`, `policykit-1`) are pulled in automatically by apt.

### Option B — Source install (any Linux)

```bash
git clone https://github.com/cuishengjia/kraken-rgb-mini.git
cd kraken-rgb-mini
./install.sh
```

The installer asks for `sudo` once (to drop the udev rule into `/etc/udev/rules.d/`). Files land per-user:

| Path | Purpose |
|---|---|
| `~/.local/bin/kraken-color` | Executable (must be in `$PATH`) |
| `~/.local/share/applications/kraken-color.desktop` | App-menu entry |
| `/etc/udev/rules.d/71-liquidctl-hidraw.rules` | Hidraw permission rule (system-level, sudo) |

Install the dependencies yourself first:

```bash
sudo apt install liquidctl zenity policykit-1
```

### After install

The udev rule applies via `uaccess` ACLs, which are tied to your active local seat session. If `liquidctl status` still says `could not open` immediately after install, log out and back in (or reboot) so the session picks up fresh ACLs.

## Uninstall

### Removing the `.deb` install

```bash
sudo apt remove kraken-rgb-mini             # keep any config (none currently)
sudo apt remove --purge kraken-rgb-mini     # remove everything including the udev rule
```

### Removing the source install

```bash
cd kraken-rgb-mini       # the cloned repo directory
./uninstall.sh
```

This removes the binary, desktop entry, udev rule, and the runtime error log at `${XDG_RUNTIME_DIR:-/tmp}/kraken-rgb-mini.err`. Asks for `sudo` once to delete the udev rule.

### What's NOT removed

Neither uninstaller touches:

- `liquidctl`, `zenity`, `policykit-1` — uninstall with `sudo apt remove --purge liquidctl zenity policykit-1` if you also want them gone.
- The Linux kernel module `nzxt-kraken2` — it ships with the kernel itself; if you want to disable it, add `blacklist nzxt-kraken2` to a file under `/etc/modprobe.d/`.

## Usage

After install, either:

- Open the application menu and search **"Kraken RGB"**, or
- Run `kraken-color` from a terminal.

Walk through 4 dialogs: channel (`sync` / `ring` / `logo`) → effect mode → color(s) → animation speed. The pump LED updates immediately.

## Troubleshooting

If the GUI says "Applied" but the LED doesn't change:

1. Check `ls -la /dev/hidraw*` — the Kraken's hidraw entry should end with `+` (ACL applied). If not, log out and back in (or reboot).
2. If you have CoolerControl installed and active, its daemon may be overwriting your LED state. Stop with `sudo systemctl stop coolercontrold`.
3. The full troubleshooting tree lives in [docs/troubleshooting.md](docs/troubleshooting.md).

## How it works

The architecture is dead simple — Bash → Zenity → liquidctl → hidraw. Read [docs/how-it-works.md](docs/how-it-works.md) for the architecture diagram and an explanation of the `sync`-channel workaround.

## Contributing

This project is in **passive maintenance** — issues and PRs are read and merged when correct, but the maintainer does not actively develop new features. See [CONTRIBUTING.md](CONTRIBUTING.md) for what makes a good bug report.

## License

[GPL-3.0-or-later](LICENSE), to match the upstream `liquidctl` library.

## Disclaimer

This is an **unofficial community tool**. Not affiliated with, endorsed by, or sponsored by NZXT Inc. "NZXT" and "Kraken" are trademarks of their respective owners. Use at your own risk.
