---
type: learning-card
created: 2026-06-02
source: "[# leewow-web 项目架构复盘](../../02_Projects/Leewow/Leewow-Web/# leewow-web 项目架构复盘.md)"
project: Leewow
priority: P1
status: todo
---

# Leewow 商品 VM 与宽类型收敛

## 学习目标
- 理解宽类型、多字段 fallback、组件内 `as` 对长期维护的影响。
- 学会用单一 VM 函数承接历史字段兼容。
- 建立「宽类型禁止进组件」的组件边界习惯。

## 需要研究的问题
- `IWhiteProductItem` 的哪些字段来自历史兼容，哪些是当前业务真实需要？
- `getProductName`、`getProductImage` 等 fallback 是否应集中到 `toProductCardVM(raw)`？
- VM 类型如何同时服务 ProductPicker、TemplatePanel、商品包详情？
- 后端 DTO 尚未统一时，前端如何逐步收敛而不阻断迭代？

## 练习产物
- 设计 `ProductCardVM` 字段表。
- 为 `toProductCardVM(raw): ProductCardVM` 写伪代码。
- 列出组件不得接收 raw DTO 的 Review 规则。

## 关联材料
- `IWhiteProductItem`
- `ProductPicker`
- `TemplatePanel`
- `utils/product-package/normalize.ts`

