# Troubleshooting

## "GUI shows 'Applied' but the pump LED doesn't change"

This is the most common report. There are several possible causes — work through them in this order.

### A. Permissions issue (most common)

The upstream `liquidctl` Debian package's bundled udev rules cover `/dev/bus/usb/...` but **not** `/dev/hidraw*`, which is the device file Kraken X gen2 actually uses.

**Verify:**
```bash
ls -la /dev/hidraw*
```
The Kraken's hidraw entry should have a `+` in the permissions field (e.g. `crw-rw----+`). The `+` means an ACL is applied granting access to your user.

**Fix:** make sure our `71-liquidctl-hidraw.rules` is installed:
```bash
ls /etc/udev/rules.d/71-liquidctl-hidraw.rules /usr/lib/udev/rules.d/71-liquidctl-hidraw.rules 2>/dev/null
```
If neither path exists, the installer didn't run successfully. Re-run `./install.sh` (source) or reinstall the .deb.

If the file is there but the `+` is missing, force-trigger udev:
```bash
sudo udevadm control --reload-rules
sudo udevadm trigger --action=add --subsystem-match=hidraw
```
Or log out and back in (or reboot) to refresh `uaccess` ACLs in your seat session.

### B. CoolerControl daemon is running

If you have CoolerControl installed, its `coolercontrold` daemon polls the Kraken every second or two and may overwrite your LED state.

**Verify:**
```bash
systemctl is-active coolercontrold
```

**Fix (option 1):** stop and disable it:
```bash
sudo systemctl disable --now coolercontrold
```

**Fix (option 2):** keep CoolerControl running (you may want it for fan curves and temperature monitoring), and accept that LED control is unreliable while CC is up. Stop CC briefly when you want to change colors.

### C. Kernel driver `nzxt-kraken2` interfering

Modern kernels (5.13+) include a built-in `nzxt-kraken2` hwmon driver that exposes Kraken sensors via `/sys/class/hwmon/`. Sometimes its periodic polling conflicts with liquidctl writes.

**Verify:**
```bash
lsmod | grep nzxt
```

**Fix (temporary):**
```bash
sudo modprobe -r nzxt-kraken2
```

**Fix (permanent):**
```bash
echo "blacklist nzxt-kraken2" | sudo tee /etc/modprobe.d/blacklist-nzxt-kraken2.conf
```

> Trade-off: blacklisting loses lm-sensors integration for the Kraken (you can still read sensors via `liquidctl status`).

### D. The `sync` channel firmware bug

On Kraken X gen2 firmware 6.x, the `sync` lighting channel silently no-ops. Our script works around this internally (when you pick `sync` in the GUI it dispatches to `ring` + `logo` separately).

If you're calling liquidctl directly without our wrapper:
```bash
# Doesn't work:
liquidctl set sync color fixed ff0000
# Workaround:
liquidctl set ring color fixed ff0000
liquidctl set logo color fixed ff0000
```

## "GUI doesn't launch from app menu"

- Cinnamon menu cache may be stale → log out and back in
- Check the desktop file is in the right location:
  ```bash
  ls ~/.local/share/applications/kraken-color.desktop      # source install
  ls /usr/share/applications/kraken-color.desktop          # .deb install
  ```
- Validate it: `desktop-file-validate /path/to/kraken-color.desktop`

## "GUI launches but is missing dialog options"

Likely a Zenity version mismatch. Check with:
```bash
zenity --version
```
The script needs Zenity ≥ 3.20 (released 2016). All current distros ship newer versions.

## "Installer wants sudo every time"

`install.sh` needs sudo **once** (to install the udev rule under `/etc/udev/rules.d/`). After that, `kraken-color` should not need any sudo, because the udev rule grants your user access via ACLs.

If `kraken-color` still prompts for password (via pkexec) after the udev rule is in place, see section A above.

## Still stuck?

Open an issue using the [bug report template](https://github.com/cuishengjia/kraken-rgb-mini/issues/new?template=bug_report.yml). Include the diagnostic info listed in [CONTRIBUTING.md](../CONTRIBUTING.md).
