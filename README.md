# WorkBuddy 5.11.6 — loong64 免安装二进制包

从 [kota-rina3/hokeshi](https://github.com/kota-rina3/hokeshi) 的 `workbuddy-5.11.6` release
（WorkBuddy for Linux v5.11.6，2026-12-03，当前最新版）的 loong64 deb 解包重制的
**自包含、解压即用**二进制包。

WorkBuddy 是腾讯的 AI Agent 办公工具（Electron 应用，Node v22.21.1）。原 deb 只适配 loong64 架构，
本仓库把它转成不依赖 dpkg/APT 的二进制包，解压到任意目录即可运行。

## 安装说明

### 方式一：免安装运行（推荐，无需 root）

```bash
# 1. 下载
wget https://github.com/tsuibin/WorkBuddy-loong64-binary/releases/download/v5.11.6-loong64/workbuddy-5.11.6-loong64-binary.tar.gz

# 2. 校验（可选但推荐）
sha256sum workbuddy-5.11.6-loong64-binary.tar.gz
# 应等于 4368409f6531d6ab630efa59fad5afeef5ae9bb6a03b0161d089bfd1a1daeb2c
# 完整校验见仓库 SHA256SUMS

# 3. 解压
tar xzf workbuddy-5.11.6-loong64-binary.tar.gz
cd workbuddy-5.11.6-loong64

# 4. 运行
./run.sh
# 或带参数：./run.sh --version
```

`run.sh` 用相对路径定位启动器，解压到任意目录都能跑，不硬编码 `/opt`。

### 方式二：安装到系统（需 root）

```bash
cd workbuddy-5.11.6-loong64
sudo ./install.sh
```

会做：
- 复制文件到 `/opt/apps/cn.workbuddy.otohime/`
- 软链 `/usr/local/bin/workbuddy` → `workbuddy.sh`
- 复制 desktop 文件到 `/usr/share/applications/`

之后可命令行输入 `workbuddy` 启动，或从应用菜单打开 WorkBuddy。

### 环境要求

- 架构：loongarch64（新世界 lp64d），需系统 loader `/lib64/ld-linux-loongarch-lp64d.so.1`。
- 原 deb `Depends: python3-pip, git`；免安装模式不强制检查，但部分功能（如调用 git）需要系统有对应命令。
- 图形环境：需要 X11/Wayland 显示服务器（Electron GUI）。无显示时 `run.sh --version` 仍能打印初始化日志。

## 文件与校验

| 文件 | 大小 | sha256 |
|---|---|---|
| `workbuddy-5.11.6-loong64-binary.tar.gz` | 240 MB | `4368409f6531d6ab630efa59fad5afeef5ae9bb6a03b0161d089bfd1a1daeb2c` |
| 原始 `cn.workbuddy.otohime_5.11.6_loong64.deb`（仅作追溯，未上传） | 176,818,192 | `3c4074abb0a3c1727a9d72addf8014ee681ef5fc4ac14531ee54350df17f69d5` |

原 deb 的 sha256 与 GitHub 官方资产 digest 一致。

## 包内容

- `files/workbuddy` — 主程序，ELF 64-bit LoongArch64（lp64d），230 MB，Electron 39.2.7
- `files/resources/app.asar`（173 MB）— 应用主体（Node v22.21.1）
- `files/workbuddy.sh` — 上游启动脚本（`--no-sandbox`）
- `files/` 下还有 chromium 运行库（libEGL/libGLESv2/libffmpeg/libvulkan/swiftshader）、locales、图标
- `entries/` — desktop 文件与各尺寸 PNG；`info` — 原包元信息
- `run.sh` / `install.sh` — 启动与安装脚本

## 验证状态

在 Loongnix Server 23.3 / loongarch64 / 内核 6.6.52 上：
- 主程序 `file` 确认为 LoongArch64 ELF、lp64d loader；`ldd` 无缺失依赖。
- `workbuddy --version` 直接运行成功（打印 WorkBuddy 初始化日志，rc=0）。
- tar.gz 解压到临时目录后 `./run.sh --version` 同样成功，证明相对路径启动可用。

未做：带图形界面的交互式使用测试（本机无桌面；需 X11/Wayland + 真实显示）。

## 重制方法

见 [`scripts/build-binary-package.sh`](scripts/build-binary-package.sh) 与 [`BUILD-REPORT.md`](BUILD-REPORT.md)。

```bash
bash scripts/build-binary-package.sh 5.11.6
```

脚本会下载 deb、用 GitHub 官方 digest 校验、ar 解包、组装免安装目录、打包并生成 SHA256SUMS。

## 许可

WorkBuddy 版权归原作者（tencent/腾讯）；本仓库只做格式转换（deb → 免安装二进制包），
不修改原程序内容，保留原包 LICENSE。
