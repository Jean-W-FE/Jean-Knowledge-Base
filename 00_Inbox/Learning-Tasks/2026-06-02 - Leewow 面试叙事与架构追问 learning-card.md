---
type: learning-card
created: 2026-06-02
source: "[# leewow-web 项目架构复盘](../../02_Projects/Leewow/Leewow-Web/# leewow-web 项目架构复盘.md)"
project: Leewow
priority: P2
status: todo
---

# Leewow 面试叙事与架构追问

## 学习目标
- 准备 3 分钟「ItemOS 商品权限 + 积分购买」端到端叙事。
- 能回答 Monorepo、API 分层、SSE、RSC/Client、缓存失效等追问。
- 把项目经验转成问题、取舍、实现、风险、改进的表达结构。

## 需要研究的问题
- 为什么 Java 走 `/v2`，BFF 不走 `/v2`，SSR 时 base URL 如何解析？
- L1/L2/L3 各举一个接口，如何解释 SSE 留在 L3？
- `staleTime: Infinity` 在商品列表中什么时候合适，什么时候必须失效？
- 第二宿主复用 L2 时，哪些注入点和例外要提前说清？

## 练习产物
- 写一版 3 分钟项目叙事草稿。
- 为架构、业务、React/Next、工程化、性能各准备 3 个追问答案。
- 整理一张「问题 -> 取舍 -> 实现 -> 风险 -> 后续改进」讲述模板。

## 关联材料
- `api-layering.md`
- `itemos-product-api.md`
- `services-client-http-inventory.md`
- `vercel-react-best-practices`

