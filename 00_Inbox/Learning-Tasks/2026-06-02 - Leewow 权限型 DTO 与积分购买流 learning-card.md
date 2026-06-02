---
type: learning-card
created: 2026-06-02
source: "[# leewow-web 项目架构复盘](../../02_Projects/Leewow/Leewow-Web/# leewow-web 项目架构复盘.md)"
project: Leewow
priority: P1
status: todo
---

# Leewow 权限型 DTO 与积分购买流

## 学习目标
- 掌握 `hasAccess`、`extra` 服务端过滤、积分购买、购买后刷新详情的业务链路。
- 能设计 `idle -> purchasing -> refreshDetail -> unlocked` 的 UI 状态机。
- 理解 402 积分不足、事务回滚、前端提示与数据刷新之间的关系。

## 需要研究的问题
- `extra` 为 JSON 字符串时，parse 失败、缺字段、无权限分别如何降级？
- 为什么购买成功后需要再次请求 detail，而不是直接乐观写完整素材？
- 402 积分不足应如何映射到 i18n key 和专用 toast？
- 未解锁状态下，详情页哪些素材可展示，哪些必须隐藏？

## 练习产物
- 写一个购买流状态机草图。
- 整理 `mapItemosError(code) -> i18n key` 的错误码映射清单。
- 设计未解锁、购买中、已解锁三态 CTA 的数据依赖表。

## 关联材料
- `docs/itemos-product-api.md`
- `ProductPackages/DetailModal`
- `utils/product-package/normalize.ts`

