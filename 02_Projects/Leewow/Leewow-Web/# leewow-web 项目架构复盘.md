
仓库现状（Monorepo、`@lw-web` 主站、ItemOS 商品/生图/工作台域、工程文档与 `itemos-product-api` 契约）

---

## 1. 项目背景

leewow-web 是 Leewow 前端的 pnpm Monorepo：
- 主站 `@lw-web`（Next.js App Router + `next-intl`）承载 ItemOS B2B——面向租户的商品定制、AI 生图、工作台编排、商品包（积分购买）、历史任务与工具集等能力。
- 共享包包括
	- `@lw-ui`、
	- `@lw/api`（协议层）、
	- `@lw/services`（领域服务）
	- `@lw/http`
	- `@lw/auth`
	- `@lw/i18n`
	- `@lw/store`。
	- 后端以 Java B2B（`/v2/api/...`）为主，辅以 Python（`api/v1/*`）与 Next BFF（如 `api/generation/upload`）。

团队同时在推进 H5→Web 迁移、API 三层治理、SEO/国际化 等并行线，文档集中在 `projects/web/docs/engineering/` 与 `.agents/skills/lw-monorepo`。

---

## 2. 核心业务问题

|域|业务问题|
|---|---|
|生图与交付|上传 → 直连生成 → SSE 任务流 → 审核/历史恢复；多入口（Agent、Workspace）需同一套编排|
|工作台|多白品选品、参考图、数量、批量生图与结果瀑布流；与模板/商品字段形态不一致时的展示兜底|
|ItemOS 商品包|上架商品列表/详情；按 `product_owner` 权限裁剪 extra（无权限隐藏图/视频）；积分购买 → 定制品 + 使用权|
|定制品|`saveOrUpdate`、我的商品列表；与购买、生图结果联动|
|商业化|订阅/积分、版权检测、Listing 两步生成等横切能力|
|协作|多人分支、`feat/jean_seo` 集成、开工前需求备案，降低 AI/人工改错层|

---

## 3. 技术难点

1. 双通道 HTTP：浏览器 `/v2` Java、BFF 同源、`PYTHON_UPSTREAM`；`proxy.ts` matcher 与 `javaPath` 前缀错一位即 307 到 `/zh-CN/v2/...`。
2. 长链路异步：`directGenerate` + SSE + 批次恢复；断线、重复订阅、与 React Query 缓存键的边界。
3. 权限型 DTO：`extra` 为 JSON 字符串且服务端按租户过滤；前端需 `hasAccess` + parse + UI 降级（预览 vs 完整素材）。
4. 多形态商品模型：白品模板、ItemOS 商品、定制品字段命名混用（camel/snake、多别名封面），归一化集中在 L3 但仍有「宽类型 + 运行时 pick」。
5. Monorepo 分层纪律：L1/L2/L3 已文档化，历史代码仍有 L3 直写 `webHttp`、SSE 特例、部分路径未完全下沉 `@lw/api`。
6. i18n + SEO + RSC/Client 边界：`app/[lang]`、用户可见文案规范、性能（barrel、动态加载）与业务迭代并行。

---

## 4. 当前实现方案

UI 层L3 Web 门面L2 @lw/servicesL1 @lw/api传输"app/[langcomponents/business/{Domain}hooks/**services/client/**React Query + queryKeyscreateXService(apiClient)modules: product-package, b2b-deliveries, ...apiClient / webHttp/v2/api/itemos/...api/generation/* → BFFstreamTask SSE

ItemOS 商品包（与 `docs/itemos-product-api.md` 对齐）

- L1：`packages/api/src/modules/product-package` — `listProducts` / `getProductDetail` / `purchaseProduct`。
- L2：`packages/services/src/product-package` 薄封装。
- L3：`product-packages.ts` + `utils/product-package/normalize.ts`（字段兼容、`hasAccess`、`priceCredits`）。
- UI：`ProductPackages/DetailModal` — 未解锁展示积分价，购买后刷新详情拿完整 `extra`。

生图

- `generationService`：上传走 BFF，生成/刀板走 `b2bDeliveries`，流式在 L3 文档化例外。
- 工程文档按模块拆分：`generation/agent.md`、`workspace-products.md`、`history.md` 等。

治理

- Biome 限制组件直引 `@lw/http`；BFF 禁止万能 catch-all；`ai-prework-spec` 开工备案。

---

## 5. 存在的问题

| 类别         | 表现                                                                                          |
| ---------- | ------------------------------------------------------------------------------------------- |
| 分层不彻底      | `generate.ts` 等仍含 ItemOS 路径直写 `webHttp`；与 `product-package` 模块并存，新人易重复造 path                |
| 类型与运行时双轨   | `IWhiteProductItem` 上大量 `as` 与多字段兜底（`getProductName`/`getProductImage`），说明后端/历史接口未收敛到单一视图模型 |
| `extra` 契约 | 字符串 JSON + 服务端过滤列表与文档需人工同步；前端 parse 失败、缺字段时策略分散                                             |
| 测试与契约      | 工程文档丰富，但 L1 DTO 与 normalize 的自动化契约测试（含 `hasAccess=false` 快照）不明显                             |
| SSE/任务状态   | 多 hook 编排，回归成本高；与「禁止组件裸 HTTP」一样依赖 Review 而非全链路类型约束                                          |
| 文档与代码漂移    | `my-products` 与 `product-package` 命名并存；inventory 文档需持续维护                                    |

---

## 6. 更优解

1. ItemOS 全量进 L1：`saveOrUpdateCustomizedProduct`、`fetchCustomizedProducts` 迁入 `@lw/api` 的 `itemos` 或 `customized` 模块，L3 只保留 normalize + React Query。
2. `extra` 结构化：L1 定义 `ItemosProductExtra` 联合类型 + zod/valibot 在 normalize 一层 parse；UI 只消费 `ParsedExtra` + `mediaLevel: 'full' | 'text-only'`。
3. 商品视图模型（VM）：`toProductCardVM(raw): ProductCardVM` 单函数，消灭组件内 10 个字段 fallback。
4. 购买流状态机：`idle → purchasing → refreshDetail → unlocked`，用 `useMutation` + 乐观 UI + 402 积分不足专用 toast（避免 generic catch）。
5. 生图编排包：把 `runEffectGenerate` / batch monitor 抽成 `@lw/services/generation-orchestrator`（无 DOM），页面只绑参数。
6. 契约测试：对 `normalizeProductPackage` 用 API 文档示例 JSON 做 snapshot；CI 与 `itemos-product-api.md` 联动。

---

## 7. 可复用的设计模式

|模式|在本项目中的体现|
|---|---|
|三层 API 门面|L1 路径+DTO → L2 用例 → L3 站点特例（auth header、列表归一、SSE）|
|Adapter / Normalize|`utils/product-package/normalize.ts` 兼容 snake/camel|
|Feature 域组件目录|`components/business/{Workspace,ProductPackages,Agent,...}`|
|Query Key 工厂|`queryKeys.*` + `staleTime: Infinity` 共享缓存（ProductPicker / TemplatePanel）|
|编排 Hook|`useWorkspaceInputState`、`useProductDetailActions` 分离 UI 与流程|
|BFF 薄路由 + Service|上传/敏感操作不走浏览器直连 COS|
|权限驱动 UI|`hasAccess` 驱动解锁态，而非前端猜权限|
|工程决策树|`api-layering.md` mermaid — 新接口放哪一层可审计|

---

## 8. 可沉淀为组件库的部分（`@lw-ui` 或业务 common）

- 瀑布流/网格选品：`ProductPicker` 的搜索 + 多选 + 上限 toast（泛化为 `SelectableMediaGrid`）。
- 积分解锁 CTA：详情 Modal 内「未解锁 / 购买中 / 已解锁」三态按钮区。
- 缩略图条 + 折叠溢出：`InputBar` 的 `thumbnailItems` / `overflowCount` 模式。
- 任务状态徽章 / 进度：生图、Generic LLM 任务共用。
- 空态 / 错误态 / Skeleton：与 `ui-visual-guidelines` 对齐的列表页模板。

业务强相关的（Workspace InputBar、Listing 配置）保留在 `business/`，只抽视觉与交互原子。

---

## 9. 可沉淀为工具库的部分

|工具|内容|
|---|---|
|`@lw/api` 扩展|`javaPath` / `pythonPath`、统一 `IResponse<T>`|
|normalize 工具集|`pickBoolean`/`pickNumber`、JSON-safe `parseExtra`|
|HTTP 路由解析|`resolveWebHttpBases`、`joinOriginAndBasePath`（已有，可文档化为独立 readme）|
|SSE 客户端|重连、Last-Event-ID、与 ky 并列的「流式通道」封装|
|版权/积分错误码映射|`mapItemosError(code) → i18n key`|

避免把 React Query wrapper 过早打进 `@lw/http`；查询策略留在 web 层。

---

## 10. 可沉淀为工程规范的部分

已有且值得继续强化：

- 开工前备案（`ai-prework-spec.md`）+ PR Review 对照域文档。
- BFF 路由治理（禁止 `[...path]` 混域、显式 upstream）。
- HTTP 三入口（`apiClient` / `webHttp` / SSE 例外）+ `proxy.ts` checklist。
- 组件分层 + PascalCase 目录 + barrel。
- i18n 用户可见文案规则。
- Git：禁止 `--no-verify`、集成分支流程。

建议新增：

- ItemOS DTO 变更 checklist（改 Java 字段 → 改 md → 改 types → 改 normalize → 改 snapshot）。
- 「宽类型禁止进组件」：组件只接 VM 类型。

---

## 11. 如果面试官追问，会问哪些问题

架构

- 为什么 Java 走 `/v2` 而 BFF 不走？SSR 时 base URL 如何解析？
- L1/L2/L3 各举一个你加的接口，说明为什么 SSE 留在 L3。
- Monorepo 下如何避免 `@lw-ui` 依赖业务包？

业务

- `hasAccess=false` 时前端如何设计商品详情页（防泄露 URL、SEO 预览）？
- 积分购买 402 与事务回滚对用户 UI 的影响？购买成功后为什么要再请求 detail？
- 生图链路如果 SSE 断了，如何恢复批次？

React/Next

- `ProductPicker` 与 `TemplatePanel` 共用 `queryKey` 时，为什么 `open` 时还要 `refetch`？
- Workspace 里 `setTimeout` 220ms 做删除动画，对状态一致性有什么风险？
- RSC 与 Client 边界在你负责模块里怎么划？

工程化

- 如何用 Biome `noRestrictedImports` enforce 分层？违规了怎么修？
- 多人集成分支冲突时，API 文档与代码谁先为准？

性能

- `staleTime: Infinity` 什么场景合适？商品列表上架新货怎么失效缓存？

---

## 12. 该项目反映出的能力短板（坦诚向）

结合仓库痕迹，可推断的待加强方向（你若已改进可对照自检）：

1. 契约先行：后端 md 很细，但前端类型/normalize/测试闭环仍可加强，易出现「文档对了、边界 case 漏了」。
2. 模型收敛：多别名、宽类型说明对领域建模与推动后端统一 DTO 的经验还可沉淀。
3. 异步编排可测性：SSE + 多 hook 更偏经验驱动，系统化测试与可观测性（日志、任务 id 追踪）在代码里不够显眼。
4. 分层执行一致性：规范完善，但历史 L3 直连接口说明迁移与债务偿还的节奏要把控。
5. 跨端复用叙事：Monorepo 包划分清晰，但若被问「第二宿主（Admin）复用 L2」，需要能讲清注入点与例外列表。

---

## 13. 下一步学习建议

|优先级|方向|行动|
|---|---|---|
|P0|领域建模 + 契约测试|为 `product-package` normalize 写 snapshot；读透 `itemos-product-api.md` 与 `types.ts` 逐字段对照|
|P0|完成 API 分层 P1 盘点|跟 `services-client-http-inventory.md` 迁完剩余裸 `HTTP`|
|P1|SSE / 长任务|读 Vercel/React 文档 + 项目 `agent/stream.ts`；画状态机图|
|P1|Next 15+ 模式|RSC 序列化边界、`after()` 非阻塞、Suspense 拆分（对照 vercel-react-best-practices）|
|P2|可观测性|购买/生图关键路径加结构化日志或 Sentry breadcrumb|
|P2|面试叙事|用本文 §4–§6 准备 3 分钟「ItemOS 商品权限 + 积分购买」端到端故事|

---

总结：项目已具备 Monorepo + 三层 API + 域文档 + BFF 治理 的成熟骨架；当前主要矛盾是 历史宽类型 / L3 直连接口 / 异步生图编排 与 规范落地最后一公里。你打开的 `itemos-product-api.md` 正是「权限型 DTO + 商业化」的典型战场，把 L1 补全 + normalize 测试 + 购买状态机 做扎实，就是高性价比的下一阶段。

如需把某一条（例如只做「商品包域」或只做「生图域」）展开成面试口述稿或需求备案表，可以指定章节我按 `ai-prework-spec` 模板再写一版。