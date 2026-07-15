---
name: code-simplifier
description: Review 阶段简化 diff：删冗余、保持行为与安全强度不变。
---

# code-simplifier

## 何时用

实现完成后、合并前收敛改动。

## 原则

- 不改变对外行为与加密强度
- 删除死代码、重复分支、无用注释
- 不「顺手」加功能
- 对照 `docs/common-errors/`

## 输出

简短列表：删除/合并了什么；刻意未改什么。
