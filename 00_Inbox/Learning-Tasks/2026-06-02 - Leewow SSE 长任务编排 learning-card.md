---
type: learning-card
created: 2026-06-02
source: "[# leewow-web 项目架构复盘](../../02_Projects/Leewow/Leewow-Web/# leewow-web 项目架构复盘.md)"
project: Leewow
priority: P1
status: todo
---

# Leewow SSE 长任务编排

## 学习目标
- 理解上传、直连生成、SSE 任务流、批次恢复的端到端链路。
- 能画出生图任务状态机，并识别断线、重复订阅、缓存键边界。
- 研究如何把生图编排抽成无 DOM 的服务包。

## 需要研究的问题
- `directGenerate + SSE + batch monitor` 的关键状态有哪些？
- SSE 断线后，如何用任务 id 或批次 id 恢复？
- React Query cache key 与 SSE 事件流之间如何避免重复写入？
- `runEffectGenerate` / batch monitor 抽到 `@lw/services/generation-orchestrator` 后，页面还应保留哪些职责？

## 练习产物
- 画一张生图状态机图：idle、uploading、generating、streaming、recovering、done、failed。
- 整理一份 SSE 客户端能力清单：重连、Last-Event-ID、去重、取消订阅、日志追踪。
- 为一个 hook 写测试清单：断线、重复订阅、恢复、缓存失效。

## 关联材料
- `projects/web/docs/engineering/generation/agent.md`
- `projects/web/docs/engineering/workspace-products.md`
- `agent/stream.ts`

