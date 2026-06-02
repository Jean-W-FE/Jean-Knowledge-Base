---
type: learning-card
created: 2026-06-02
source: "[# leewow-web 项目架构复盘](../../02_Projects/Leewow/Leewow-Web/# leewow-web 项目架构复盘.md)"
project: Leewow
priority: P0
status: todo
---

# Leewow API 三层分层治理

## 学习目标
- 掌握 L1 `@lw/api`、L2 `@lw/services`、L3 Web 门面的职责边界。
- 能判断新接口应放在哪一层，以及哪些场景可以保留 L3 例外。
- 学会用工程规则约束组件裸 HTTP 与历史直连路径。

## 需要研究的问题
- `generate.ts` 等历史 L3 直写 `webHttp` 的迁移路径是什么？
- `saveOrUpdateCustomizedProduct`、`fetchCustomizedProducts` 应如何进入 `@lw/api`？
- SSE 为什么可作为 L3 文档化例外，例外边界如何写清楚？
- Biome `noRestrictedImports` 如何 enforce 组件不直引 `@lw/http`？

## 练习产物
- 盘点 `services-client-http-inventory.md` 中剩余裸 HTTP。
- 为一个 ItemOS 接口写出 L1/L2/L3 分层迁移草案。
- 写一段 Review checklist：路径、DTO、服务封装、React Query、UI 归一化。

## 关联材料
- `projects/web/docs/engineering/api-layering.md`
- `projects/web/docs/engineering/services-client-http-inventory.md`
- `packages/api/src/modules/product-package`
- `packages/services/src/product-package`

