# 工具与脚本

开发环境辅助，非 Cursor Agent 规则正文。

| 路径 | 说明 |
|------|------|
| `android-device-mirror.md` | scrcpy 真机镜像说明 |
| `scripts/` | Android 镜像 + flutter run；**`bootstrap-cursor-rules.sh`** 拷规则到新项目 |
| `vscode/tasks.android-mirror.json` | VS Code / Cursor Tasks 模板 |

## 复制到新项目

```bash
mkdir -p scripts .vscode
cp /Users/flynn/Desktop/rules/tooling/scripts/*.sh scripts/
chmod +x scripts/*.sh
cp /Users/flynn/Desktop/rules/tooling/vscode/tasks.android-mirror.json .vscode/tasks.json
```
