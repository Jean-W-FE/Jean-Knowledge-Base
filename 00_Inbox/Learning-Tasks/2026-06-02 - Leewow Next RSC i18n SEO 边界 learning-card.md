---
type: learning-card
created: 2026-06-02
source: "[# leewow-web 项目架构复盘](../../02_Projects/Leewow/Leewow-Web/# leewow-web 项目架构复盘.md)"
project: Leewow
priority: P1
status: todo
---

# Leewow Next RSC i18n SEO 边界

## 学习目标
- 理解 `app/[lang]`、`next-intl`、RSC/Client 边界对业务模块的影响。
- 掌握用户可见文案、SEO、动态加载和性能治理的协同方式。
- 研究 Next 15+ 模式在 Leewow Web 中的适用点。

## 需要研究的问题
- 哪些数据适合在 RSC 获取，哪些必须下沉到 Client hook？
- `next-intl` 下用户可见文案如何避免遗漏与硬编码？
- `after()`、Suspense 拆分、动态加载分别适合哪些业务路径？
- 商品详情、解锁预览、SEO 内容之间如何避免权限泄露？

## 练习产物
- 选一个业务模块，标注 RSC/Client 边界和序列化边界。
- 整理一份 i18n 用户可见文案检查表。
- 写一个 SEO + 权限预览页面的风险清单。

## 关联材料
- `app/[lang]`
- `projects/web/docs/engineering/vercel-react-best-practices`
- `projects/web/docs/engineering/ui-visual-guidelines`

