---
description: 只改用户指定问题，不重构、不附带改动
alwaysApply: true
---

# 最小范围改动

用户提出具体问题时，**只解决该问题**，不得借机重构或改动无关逻辑。

## 必须

- 改动范围 **严格限定** 在用户描述的问题内
- 优先 **最小 diff**：能加一行解决的，不要改方法结构
- 保留原有方法签名、调用链、控制流；除非用户明确要求重构
- 改完后自检：是否动了无关文件 / 是否改变了原有行为

## 禁止

- 顺手重构（抽方法、改命名、调整文件结构）
- 修改用户未提及的功能逻辑
- 「顺便优化」相邻代码
- 引入与当前问题无关的新状态、新抽象或新依赖

## 示例

```dart
// ❌ 用户只要求「默认 Tab 计算完再选中」，却重构了整个 loadTab/loadInitial
Future<void> _loadTabData(int tab, int generation) async { ... }

// ✅ 只加展示用 flag + 在 loadDefaultTab 首尾各补一行
state = state.copyWith(isDefaultTabResolved: false);
// ... 原有 statistics + loadTab 逻辑不变 ...
state = state.copyWith(activeTab: tab, isDefaultTabResolved: true);
```
