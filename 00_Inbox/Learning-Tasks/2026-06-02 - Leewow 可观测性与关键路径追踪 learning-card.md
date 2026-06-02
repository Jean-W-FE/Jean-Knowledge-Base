---
type: learning-card
created: 2026-06-02
source: "[# leewow-web 项目架构复盘](../../02_Projects/Leewow/Leewow-Web/# leewow-web 项目架构复盘.md)"
project: Leewow
priority: P2
status: todo
---

# Leewow 可观测性与关键路径追踪

## 学习目标
- 理解购买、生图、SSE、批次恢复等关键路径需要哪些日志与 breadcrumb。
- 学会为异步流程建立可追踪的 task id、batch id、tenant id 维度。
- 研究结构化日志与 Sentry breadcrumb 在前端业务流中的落点。

## 需要研究的问题
- 购买流失败时，哪些字段能帮助定位是积分、权限、接口还是缓存问题？
- 生图 SSE 断线时，如何记录订阅、重连、恢复、完成事件？
- 结构化日志应该放在 L2、L3 hook 还是页面事件处理器？
- 哪些日志不能包含素材 URL 或敏感权限内容？

## 练习产物
- 写一份购买流 breadcrumb 草案。
- 写一份生图任务事件追踪表。
- 整理前端日志字段白名单与敏感字段黑名单。

## 关联材料
- `generationService`
- `b2bDeliveries`
- `ProductPackages/DetailModal`

