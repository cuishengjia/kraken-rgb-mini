# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-04-26

### Added
- Initial public release.
- Zenity-based GUI walking the user through channel → mode → color(s) → speed.
- `install.sh` / `uninstall.sh` for per-user source-tree installation
  (`~/.local/bin/`, `~/.local/share/applications/`).
- `.deb` package (system-wide `/usr/bin/`, `/usr/share/applications/`),
  built by [nfpm](https://nfpm.goreleaser.com/) and published to GitHub
  Releases on every `v*` tag.
- Bundled udev rule `71-liquidctl-hidraw.rules` granting hidraw access
  to the active local user for `1e71:170e` — closes a gap in the
  liquidctl Debian package's udev rules so non-root users can talk to
  the pump without sudo.
- pkexec fallback for environments where the udev rule has not yet
  taken effect (presents a graphical password prompt instead of failing
  silently).

### Fixed
- Worked around a firmware bug on Kraken X gen2 (firmware 6.x) where
  the `sync` lighting channel silently no-ops. The script now
  dispatches user-selected `sync` requests to `ring` + `logo`
  separately, producing the same visual effect.

### Tested on
- NZXT Kraken X (X42 / X52 / X62 / X72) firmware 6.2,
  Linux Mint 22.3 (Ubuntu 24.04 base), kernel 6.17, Cinnamon DE.

[Unreleased]: https://github.com/cuishengjia/kraken-rgb-mini/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/cuishengjia/kraken-rgb-mini/releases/tag/v0.1.0
