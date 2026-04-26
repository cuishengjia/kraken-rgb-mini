# kraken-rgb-mini

> Linux 下控制 **NZXT Kraken X 二代水冷头** (`X42 / X52 / X62 / X72`) RGB 灯效的小型图形工具。

[![Lint](https://github.com/cuishengjia/kraken-rgb-mini/actions/workflows/lint.yml/badge.svg)](https://github.com/cuishengjia/kraken-rgb-mini/actions/workflows/lint.yml)
[![Release](https://img.shields.io/github/v/release/cuishengjia/kraken-rgb-mini)](https://github.com/cuishengjia/kraken-rgb-mini/releases)
[![License: GPL-3.0-or-later](https://img.shields.io/badge/License-GPL--3.0--or--later-blue.svg)](LICENSE)

[English](./README.md)

## 这是什么

一个约 150 行的 Bash 脚本，用 [`liquidctl`](https://github.com/liquidctl/liquidctl) 做底层、Zenity 做对话框。让你通过原生 GTK 色板**点选**通道 → 模式 → 颜色 → 速度，不用进终端、不用记十六进制。

## 为什么需要它

NZXT 官方 **CAM** 软件只支持 Windows。Linux 下历史上最像样的工具是 [GKraken](https://gitlab.com/leinardi/gkraken)，但 2022 年起停更、Flathub 也下架了。[CoolerControl](https://gitlab.com/coolercontrol/coolercontrol) 是当代 Kraken 工具，但它的 GUI **不支持** X 二代的 RGB 控制。

本项目专门补这一个缺口，并附赠：

- 一份 **udev 规则**（`71-liquidctl-hidraw.rules`），修复 liquidctl Debian 包缺失的 hidraw 权限 — 没它普通用户会一直撞 `could not open` 报错。
- 针对 Kraken X 二代固件 6.x 的 **`sync` 通道静默 no-op bug** 的绕过方案（详见 [docs/how-it-works.md](docs/how-it-works.md)）。

## 兼容性

✅ **维护者亲测：**
- NZXT Kraken X42 / X52 / X62 / X72 (USB id `1e71:170e`)，固件 6.2
- Linux Mint 22.3 (Ubuntu 24.04 base)，内核 6.17，Cinnamon 桌面
- 在干净 `ubuntu:24.04` 容器中安装通过

❓ **可能可用、未测试 — 欢迎反馈：**
- 同系列其他固件版本
- 其他桌面环境（GNOME / KDE / XFCE）
- Debian / Pop!_OS / Elementary 等 Ubuntu 衍生发行版

❌ **不支持：**
- Kraken Z 系列（带 LCD 屏）—— 请用 [CoolerControl](https://gitlab.com/coolercontrol/coolercontrol)
- Kraken X 一代（`1e71:1714`）—— Asetek 协议，完全不同

完整矩阵：[docs/compatibility.md](docs/compatibility.md)。

## 安装

### 方式 A — `.deb` 包（Ubuntu / Debian / Mint 推荐）

从 [Releases](https://github.com/cuishengjia/kraken-rgb-mini/releases) 下最新的 `.deb`，然后安装：

```bash
sudo apt install ./kraken-rgb-mini_*.deb
```

系统级安装会落地：

| 路径 | 用途 |
|---|---|
| `/usr/bin/kraken-color` | 可执行文件（在所有用户的 `$PATH` 里） |
| `/usr/share/applications/kraken-color.desktop` | 应用菜单条目 |
| `/usr/lib/udev/rules.d/71-liquidctl-hidraw.rules` | hidraw 权限规则 |
| `/usr/share/doc/kraken-rgb-mini/copyright` | GPL-3.0 许可证文本 |

依赖（`liquidctl`、`zenity`、`policykit-1`）由 apt 自动拉入。

### 方式 B — 源码安装（任意 Linux）

```bash
git clone https://github.com/cuishengjia/kraken-rgb-mini.git
cd kraken-rgb-mini
./install.sh
```

安装器需要一次 sudo（用于把 udev 规则写到 `/etc/udev/rules.d/`）。文件按用户级落地：

| 路径 | 用途 |
|---|---|
| `~/.local/bin/kraken-color` | 可执行文件（必须在 `$PATH` 中） |
| `~/.local/share/applications/kraken-color.desktop` | 应用菜单条目 |
| `/etc/udev/rules.d/71-liquidctl-hidraw.rules` | hidraw 权限规则（系统级，需 sudo） |

依赖请先自行安装：

```bash
sudo apt install liquidctl zenity policykit-1
```

### 装完之后

udev 规则通过 `uaccess` ACL 生效，与你当前的本地 seat 会话绑定。如果装完后立刻 `liquidctl status` 仍报 `could not open`，注销重新登录（或重启）让会话拿到最新 ACL。

## 卸载

### 卸载 `.deb` 安装的版本

```bash
sudo apt remove kraken-rgb-mini             # 保留配置（目前无配置文件）
sudo apt remove --purge kraken-rgb-mini     # 连 udev 规则一起删干净
```

### 卸载源码安装的版本

```bash
cd kraken-rgb-mini       # 进到 clone 下来的仓库目录
./uninstall.sh
```

会清理 binary、desktop 条目、udev 规则、以及运行时错误日志 `${XDG_RUNTIME_DIR:-/tmp}/kraken-rgb-mini.err`。删 udev 规则时需要一次 sudo。

### 不会被自动清掉的东西

两个卸载脚本都**不会**碰：

- `liquidctl`、`zenity`、`policykit-1` —— 想一并删请 `sudo apt remove --purge liquidctl zenity policykit-1`
- Linux 内核模块 `nzxt-kraken2` —— 它是 kernel 自带的；想禁用就在 `/etc/modprobe.d/` 下放一个文件写 `blacklist nzxt-kraken2`

## 使用

装完后，二选一：
- 打开应用菜单搜 **"Kraken RGB"**
- 终端跑 `kraken-color`

依次通过 4 个对话框：通道（`sync` / `ring` / `logo`）→ 灯效模式 → 颜色 → 动画速度。水冷头 LED 立即生效。

## 故障排查

GUI 显示"已应用"但 LED 没变？

1. 跑 `ls -la /dev/hidraw*`，Kraken 对应那行末尾应该有 `+`（ACL 已应用）。没有的话注销重登或重启。
2. 如果装了 CoolerControl，它的 daemon 会持续覆盖 LED 状态。`sudo systemctl stop coolercontrold` 停掉。
3. 完整排查树：[docs/troubleshooting.md](docs/troubleshooting.md)。

## 工作原理

架构很简单 — Bash → Zenity → liquidctl → hidraw。详见 [docs/how-it-works.md](docs/how-it-works.md)（含架构图和 `sync` 通道绕过原理）。

## 贡献

本项目采用**被动维护**模式 — issue 和 PR 会被读和合并，但维护者不主动开发新功能。提 bug 报告前请看 [CONTRIBUTING.md](CONTRIBUTING.md)。

## 许可证

[GPL-3.0-or-later](LICENSE)，与上游 `liquidctl` 一致。

## 免责声明

本项目是**社区非官方工具**。与 NZXT Inc. 无任何隶属、背书或赞助关系。"NZXT" 与 "Kraken" 是各自所有者的商标。使用风险自负。
