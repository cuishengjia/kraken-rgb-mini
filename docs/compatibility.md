# Compatibility Matrix

## Definitively supported

| Model | USB ID | Firmware | DE | Status |
|---|---|---|---|---|
| Kraken X42 / X52 / X62 / X72 | `1e71:170e` | 6.2 | Cinnamon (Linux Mint 22.3) | ✅ Verified by maintainer |

## Likely supported (untested, looking for reports)

| Scope | Reason |
|---|---|
| Other firmware versions of the X42/X52/X62/X72 family | Same protocol, same USB ID — unlikely to differ |
| GNOME / KDE / XFCE / MATE desktops | Zenity is GTK and works under any DE that has a display |
| Debian 12+ / Pop!_OS / Elementary / other Ubuntu derivatives | Pure Bash + apt deps — no distro-specific code |

## May work but untested — known caveats

| Model | USB ID | Caveat |
|---|---|---|
| Kraken X53 / X63 / X73 (gen3) | `1e71:2007` | Different protocol family. liquidctl supports it but mode names and channel layout differ. The script's dialog options would mostly map but some modes may fail. |
| Kraken M22 | `1e71:170e` | Same USB ID as gen2 X-series but **no logo LED** — the `sync` workaround would no-op the logo half. Not harmful, just wasteful. |

## Will not work without significant rework

| Model | USB ID | Reason |
|---|---|---|
| Kraken Z series (Z53 / Z63 / Z73 with LCD) | `1e71:300X` | LCD screen control requires entirely different stack. Use [CoolerControl](https://gitlab.com/coolercontrol/coolercontrol) — it supports the Z-series LCD natively. |
| Kraken X first-gen (X31 / X41 / X61) | `1e71:1714` | Asetek-based, different protocol entirely. liquidctl supports it but command shape differs. |
| Other NZXT products (HUE+, Hue 2, Smart Device, RGB & Fan Controller) | various | This tool is **only** for the Kraken pump head LED. Other devices need other tools. |

## Reporting your hardware

If you tried this tool on hardware not listed above — **please file a report**, even if it didn't work. Use the [hardware compatibility template](https://github.com/cuishengjia/kraken-rgb-mini/issues/new?template=new_kraken_model.yml). We update this matrix from real-world reports.
