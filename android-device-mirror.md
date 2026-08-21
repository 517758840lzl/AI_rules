---
description: Android 真机 scrcpy 镜像与 flutter run 脚本用法
globs: scripts/**/*,.vscode/tasks.json
alwaysApply: false
---

# Android 真机镜像（scrcpy）

仓库内复用脚本（从 `/Users/flynn/Desktop/rules/scripts` 拷贝）：

- `scripts/install_scrcpy_macos.sh` — 官方包安装，不依赖 Homebrew
- `scripts/android_pick_device.sh` — 解析 adb，**优先真机**、其次模拟器
- `scripts/android_mirror.sh` — 仅镜像
- `scripts/run_android_with_mirror.sh` — 镜像后 `flutter run -d <serial>`

## 约定

- 脚本必须放在项目根下 `scripts/`，内部用 `ROOT=.../..` 引用同级脚本。
- 多台设备时优先非 `emulator-*` 的 serial。
- VS Code / Cursor Task 见 `vscode/tasks.android-mirror.json`（标签：Install scrcpy / Mirror / Run + mirror）。

## 禁止

- 不要把 scrcpy 二进制提交进仓库；安装到 `~/tools/scrcpy-macos-*` 即可。
- 不要写死某台设备的 serial（除非用户明确要求）。
