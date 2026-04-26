# Contributing to kraken-rgb-mini

First: thanks for caring about an obscure Linux RGB tool.

## Maintenance posture

This project is in **passive maintenance**:

- Issues are read and triaged, usually within a few weeks.
- Pull requests for bug fixes are very welcome and merged quickly when correct.
- Pull requests broadening device support are welcome but require the submitter to confirm the change works on their hardware.
- The maintainer does **not** actively add features or guarantee response times.

If you need a more actively developed tool, look at:

- [CoolerControl](https://gitlab.com/coolercontrol/coolercontrol) — broader scope, GUI for fan curves and monitoring (but no Kraken X gen2 RGB).
- [liquidctl](https://github.com/liquidctl/liquidctl) — the upstream CLI. Contributing fixes there benefits the whole ecosystem.

## Bug reports

Please use the [issue templates](.github/ISSUE_TEMPLATE/). A useful report includes:

1. Output of `liquidctl --version && liquidctl list && liquidctl status`
2. Output of `lsb_release -a && uname -a`
3. Output of `ls -la /dev/hidraw*` and `lsusb | grep -i nzxt`
4. The exact dialog steps you took (channel / mode / colors / speed)
5. What happened on the pump LED (kept previous state / went dark / changed wrongly)
6. Contents of `${XDG_RUNTIME_DIR:-/tmp}/kraken-rgb-mini.err` if it exists

## Pull requests

Before submitting:

```bash
shellcheck -S warning bin/kraken-color install.sh uninstall.sh packaging/*.sh
desktop-file-validate share/kraken-color.desktop
```

If you change the .deb packaging, smoke test:

```bash
SEMVER=0.0.0-test podman run --rm -v "$PWD:/work:Z" -w /work -e SEMVER \
  docker.io/goreleaser/nfpm:latest pkg --packager deb --target /work/dist/test.deb
podman run --rm -v "$PWD/dist:/dist:ro" docker.io/library/ubuntu:24.04 \
  bash -c 'apt-get update -qq && apt-get install -y -qq /dist/test.deb'
```

Update [`CHANGELOG.md`](CHANGELOG.md) under the `[Unreleased]` section.

## Licensing

By contributing you agree that your work is licensed under the same GPL-3.0-or-later as the project.
