# WorkBuddy 最新版 loong64 二进制安装包制作报告

日期：2026-12-19。源：GitHub release `kota-rina3/hokeshi`，最新版 **workbuddy-5.11.6**
（WorkBuddy for Linux v5.11.6，2026-12-03 发布；此前用的 5.5.6 是 2026-09-28）。

## 版本调查

列出 hokeshi 全部 99 个 release，workbuddy 系列共 6 个：
`5.11.6`(2026-12-03) > `5.5.6`(2026-09-28) > `5.5.4` > `5.5.3` > `5.4.7` > `5.3.14`。
**最新为 5.11.6**，其 loong64 资产 `cn.workbuddy.otohime_5.11.6_loong64.deb`（176,818,192 字节）。

## 产物

| 文件 | 大小 | sha256 |
|---|---|---|
| `cn.workbuddy.otohime_5.11.6_loong64.deb`（原包） | 176,818,192 | `3c4074abb0a3c1727a9d72addf8014ee681ef5fc4ac14531ee54350df17f69d5` |
| `workbuddy-5.11.6-loong64-binary.tar.gz`（自制冷安装二进制包） | 240 MB | `4368409f6531d6ab630efa59fad5afeef5ae9bb6a03b0161d089bfd1a1daeb2c` |

原包 sha256 与 GitHub 资产公布的 digest 完全一致（`3c4074ab…`），下载可信。

## 原 deb 分析

- `ar` 解包：`debian-binary` + `control.tar.xz` + `data.tar.xz`。
- `control`：
  ```
  Package: cn.workbuddy.otohime
  Version: 5.11.6
  Architecture: loong64
  Depends: python3-pip, git
  Maintainer: tencent
  ```
- **无 maintainer scripts**；文件全在 `/opt/apps/cn.workbuddy.otohime/`（4346 个文件）。
- 关键内容：
  - `files/workbuddy` — 主程序 ELF LoongArch64（lp64d loader），230 MB，Electron 39.2.7；
  - `files/resources/app.asar` — 173 MB（5.11.6 应用主体，Node v22.21.1）；
  - `files/workbuddy.sh` — 5.11.6 新增的上游启动脚本：
    ```bash
    exec env -u ELECTRON_RUN_AS_NODE -u NODE_OPTIONS "$APP" --no-sandbox "$@"
    ```
  - `files/` 下 chromium 运行库（libEGL/libGLESv2/libffmpeg/libvulkan/swiftshader）、locales、图标；
  - `entries/` desktop 文件与各尺寸 PNG；`info` 元信息。

### 与 5.5.6 的差异

主程序完全相同（同一 Electron 39.2.7，230,574,984 字节）；app.asar 从 298 MB 缩为 173 MB
（应用内容更新）；新增 `workbuddy.sh`（启动脚本，desktop 的 Exec 也改为指向它）。

## 二进制包制作

目标：自包含、解压即用、不依赖 dpkg/APT，解压到任意目录可运行。

1. `ar x` + `xz -dc | tar -xf` 解包到 `root511/`。
2. 复制 `files/` + `entries/` + `info` 到包目录 `workbuddy-5.11.6-loong64/`。
3. `run.sh` — 相对路径启动脚本，保留上游 `workbuddy.sh` 语义：
   ```bash
   SELF_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
   exec env -u ELECTRON_RUN_AS_NODE -u NODE_OPTIONS \
     "$SELF_DIR/files/workbuddy" --no-sandbox "$@"
   ```
4. `install.sh` — 可选系统安装（root，装到 `/opt/apps/...` + 软链 `workbuddy` + desktop）。
5. `README.md` — 用法与内容说明。
6. `tar czf` 打包。

## 验证

- 主程序 `file`：ELF 64-bit LoongArch64，interpreter `/lib64/ld-linux-loongarch-lp64d.so.1`（新世界 lp64d）。
- `ldd` 无 not-found 依赖。
- **直接运行**：`workbuddy --version` 在本机成功打印 5.11.6 初始化日志
  （`[AccountService] HTTP interceptor registered`、`[NetProxy] resolveTrustedCAs: bundled=146 system=444 …`、
  Node v22.21.1 等），rc=0。`Failed to initialize cpuinfo` 是 Electron 常见非致命告警。
- **解压后 run.sh 验证**：tar.gz 解压到 `/tmp/wb511test/`，`./run.sh --version` 成功运行，
  证明相对路径启动可用。
- 原包 digest 与 GitHub 公布值一致。

## 说明

- 原 deb 依赖 `python3-pip`/`git`，免安装模式不强制检查；某些功能（如调用 git）需系统有对应命令。
- `run.sh` 解压即用；`install.sh` 提供系统集成可选路径。
- 面向 loongarch64 新世界（lp64d）。
