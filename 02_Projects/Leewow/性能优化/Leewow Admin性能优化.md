
# 项目技术栈
- Umi Max 4 
- Ant Design Pro
# 性能分析 
基于当前仓库配置与一次完整 `npm run build` 的产物，下面是针对 Leewow Admin（Umi Max 4 + Ant Design Pro） 的性能结论与可落地优化方向。

## 1. 构建与产物概览

| 指标            | 数值                                       |
| ------------- | ---------------------------------------- |
| 构建耗时（Webpack） | 约 9.7s（本机单次）                             |
| 构建峰值内存        | 约 1.67 GB RSS（对大 CI 机器有要求）               |
| `dist` 总体积    | 约 15 MB（含 map 等）                         |
| JS 文件数量       | 59 个（路由异步 + `granularChunks` 拆出的 shared） |

gzip 后最大的几块（来自构建日志）：

- `umi.*.js` ≈ 554 kB — 首屏主包，明显偏大，是 FCP/LCP/TBT 的首要矛盾。
- `framework.*.js` ≈ 67 kB — React 运行时，体量正常。
- 异步页：`p__ai-assistant__report-detail` ≈ 59 kB、`cos-js-sdk` ≈ 49 kB、`p__products__index` ≈ 42 kB、`content-monitor/overview` ≈ 38 kB、`plugin-layout` ≈ 36 kB 等。

主入口未压缩体积：`umi.*.js` 约 1.7 MB，gzip 后约 554 kB，说明依赖与业务仍大量堆在主图上。

---

## 2. 配置里做得好的地方

- `codeSplitting.jsStrategy: 'granularChunks'`：vendor 拆得更细，利于长期缓存与并行加载（HTTP/2 下通常更友好）。

config.tsLines 75-80

// 路由级拆包

// dynamicImport: {},

// 更细粒度拆分 vendor 包

codeSplitting: {

jsStrategy: 'granularChunks',

},

- 路由级异步 chunk 已存在（大量 `p__*.async.js`），说明按页懒加载在生效。
- `chunk-reload.js` + hash：缓解发版后旧 chunk 404 白屏，对「可感知稳定性」有帮助。
- `moment2dayjs` + `ignoreMomentLocale`：避免 moment 语言包膨胀（即便当前栈以 dayjs 为主，也是合理默认）。

---

## 3. 主要风险与原因推断

### （1）主包 `umi.js` 过大（最高优先级）

典型来源包括：全量 Ant Design、Pro Components、布局与全局插件、Umi Max 插件栈（request、access、locale、initialState 等） 与 大量页面共享的工具/组件 被打进主图或「过早共享 chunk」。

源码里普遍使用 `import { … } from 'antd'` 的写法；在 Umi + antd 插件下一般会做按需，但 Pro 系 + 图标 + 全局 `app.tsx` 里直接引入的 `SettingDrawer` 等 仍很容易把主包顶高。

### （2）生产环境 `source-map`

config.tsLines 31-32

// 开发：快速 source map；生产：完整 source map，便于控制台报错映射到源码（需部署 .map 或本地打开）

devtool: isDev ? 'cheap-module-source-map' : 'source-map',

- 优点：线上堆栈可读。
- 代价：构建更慢、`.map` 体积大（本仓库 `dist` 里 map 合计约数 MB级）、若误把 map 暴露到公网还有源码泄露风险。  
    若不做错误监控闭环，建议至少对生产改为 `hidden-source-map` 或仅 CI 上传 map 到 Sentry 类服务。

### （3）`dynamicImport` 被注释

Umi 仍可通过默认行为拆路由，但显式打开 `dynamicImport` 往往能更稳定地控制 loading 与拆包边界；若你希望「首屏再瘦一点」，值得对照官方文档打开并调 `loading` 组件。

### （4）重页依赖

- `react-markdown` + `remark-gfm` 仅在 `ai-assistant/report-detail` 使用是合理的，该页 gzip ~59 kB 符合预期；若再涨，可考虑改为动态 `import()` 包一层或服务端渲染 HTML。
- `cos-js-sdk-v5` 已单独 async chunk（~49 kB gzip），方向正确。

### （5）依赖清单里的「潜在死重」

`package.json` 中有 `lucide-react`、`@ant-design/plots`，当前 `src` 下未检索到引用。它们若未被引用，一般不会进 bundle，但会 污染依赖与审计面；若确实不用，可移除减轻安装与心智负担。

### （6）Browserslist 过期警告

构建时提示 `caniuse-lite is outdated`，会影响 语法降级范围与 polyfill 决策，长期可能让包略大或行为与预期不一致。建议按提示更新 db（`npx update-browserslist-db@latest`）。

### （7）运行时（未在本地跑 Lighthouse，仅作方向）

- `getInitialState` 若串行请求多、耗时长，会拖 首屏可交互；需结合 Network 与 React Profiler 看是否阻塞 layout。
- `exportStatic` + 多路由 HTML：对管理后台主要是部署形态；对 CDN/静态托管是友好，但与「首包体积」无直接抵消关系。
- `pwa: true`：二次访问可能受益，但要确认 SW 策略不会干扰调试或缓存旧主包（与你们的 `chunk-reload` 策略一起评估）。

---

## 4. 建议优先级（从投入产出比）

1. 跑可视化分析：`npm run analyze`（项目已配 `ANALYZE=1` + webpack-bundle-analyzer），确认 `umi.js` 里到底是 antd / pro-components / 哪几个业务模块 占大头。
2. 治理主包：能迁出主图的尽量迁出——例如非首屏的 Pro `SettingDrawer`、大图表、Markdown、COS SDK 的同步引用 等，保证只在路由或交互触发时加载。
3. 生产 source map 策略：按是否接监控平台，改为 hidden-source-map / 仅 CI 上传，缩短构建并减小发布物。
4. 评估 `dynamicImport` 显式配置 与 Umi 文档中的 loading 行为，避免「注释掉导致默认与预期不一致」。
5. 更新 browserslist；删除未使用依赖（确认后）。
6. 大表格/长列表页：结合业务用 虚拟滚动、分页、列裁剪（规范里也已提到）；这是运行时卡顿的主要来源之一，需针对具体页面测。

---

## 5. 建议你本地再做的两类验证

- 加载性能：Chrome DevTools → Lighthouse（移动端节流）看 LCP、TBT、JS 执行时间。
- 运行时：React Profiler + Performance 面板，针对 商品列表、内容监控、生图任务 等重页录一段，看重渲染与长任务。

如果你希望下一步落到代码上，可以指定一个目标（例如「首包 gzip 压到 400k 以下」或「只优化商品/内容监控页」），我可以基于 `npm run analyze` 的模块占比给出具体改法（含是否拆 `SettingDrawer`、是否调整 `dynamicImport` 等）