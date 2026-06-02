---
type: learning-card
created: 2026-06-02
source: "[# leewow-web 项目架构复盘](../../02_Projects/Leewow/Leewow-Web/# leewow-web 项目架构复盘.md)"
project: Leewow
priority: P0
status: todo
---

# Leewow 领域建模与契约测试

## 学习目标
- 理解 ItemOS 商品包、定制品、白品模板之间的领域模型边界。
- 建立「API 文档示例 JSON -> L1 DTO -> normalize -> VM」的契约测试闭环。
- 掌握 `hasAccess=false`、`extra` 缺失、字段别名混用时的测试策略。

## 需要研究的问题
- `itemos-product-api.md` 中的字段，哪些应进入 L1 DTO，哪些应在 normalize 层转成视图模型？
- `normalizeProductPackage` 应如何覆盖 snake/camel、多封面别名、积分价格、权限降级？
- `hasAccess=false` 时，前端快照应该断言哪些内容不可见？
- 文档、类型、normalize、snapshot 之间如何建立变更 checklist？

## 练习产物
- 写一组 `product-package` normalize snapshot 用例。
- 整理一张 ItemOS 字段对照表：后端字段、L1 类型、VM 字段、UI 使用点。
- 写一份 DTO 变更 checklist：改 Java 字段 -> 改 md -> 改 types -> 改 normalize -> 改 snapshot。

## 关联材料
- `projects/web/docs/engineering/itemos-product-api.md`
- `packages/api/src/modules/product-package`
- `utils/product-package/normalize.ts`

