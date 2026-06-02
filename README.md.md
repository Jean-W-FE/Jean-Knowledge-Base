模仿Andrej Karpathy，基于前端/产品/AI工具方向，做一套可以“自生长”的知识库。
# 目标
 
核心方向：
1. AI Coding / Codex / Claude Code / Skills
2. 前端工程化 / Nextjs / Nuxt / Monorepo / 微前端
3. Leewow / POD / 独立站 / 社媒增长 / SEO & GEO
4. 产品方案 / 需求文档 / 商业理解
5. 英语学习 / 职业转型 / 个人项目

持续研究5类问题
1. **我最近在关注什么机会？**
2. **哪些东西值得我深入学习？**
3. **哪些项目/工具/案例可以变成我的产品灵感？**
4. **我的前端、产品、AI 能力如何沉淀成可复用模块？**
5. **哪些内容可以转化成小红书、网站文章、GitHub 项目库、独立站素材？**

系统核心流程
- 输入：碎片化信息、灵感、网页、代码方案、聊天记录、项目文档
- 处理：AI 清洗、分类、总结、重写、建立双链、生成索引
- 输出：可检索、可复用、可组合的知识模块

最终效果
```
用户提问：
“我之前关于 Leewow 社媒增长工具、用户画像、AI 素材工作流讨论过什么？”

知识库可以返回：
- 相关笔记
- 关键决策
- 未完成事项
- 可复用 Prompt
- 可落地功能模块
- 下一步行动建议
```

# 项目目录结构
```
Jean-Knowledge-Base/
├── 00_Inbox/                 # 原始输入区，什么都可以先扔这里
├── 01_Daily/                 # 每日记录
├── 02_Projects/              # 项目知识
│   ├── Leewow/
│   ├── Jean-Nextjs-Site/
│   ├── AI-Social-Content-Agent/
│   └── Obsidian-KB-System/
├── 03_Areas/                 # 长期领域
│   ├── Frontend/
│   ├── AI-Coding/
│   ├── Business/
│   ├── SEO-GEO/
│   ├── Career/
│   └── English/
├── 04_Resources/             # 资料库
│   ├── Articles/
│   ├── Papers/
│   ├── Videos/
│   ├── Books/
│   └── Tools/
├── 05_Permanent/             # 被提炼后的永久笔记
├── 06_Prompts/               # Prompt 模板库
├── 07_Maps/                  # MOC/索引页
├── 08_Outputs/               # 文章、方案、需求文档、发布内容
├── 09_Archive/               # 归档
├── _templates/               # 模板
├── _scripts/                 # 自动化脚本
├── _codex/                   # Codex 任务说明、规则、日志
└── AGENTS.md                 # 给 Codex 的总指令
```
  
![[Pasted image 20260602105320.png]]

# 核心文件
1. AGENTS.md : 让Codex 理解知识库规则
2. templates/Daily Note： 每日笔记模板（可以粗糙的写，整理工作交给codex）
3. templates/Inbox Capture：Inbox 输入模板（记录看到的网页、聊天记录、想法、产品灵感）

# Codex 核心工作流

## 工作流 A：整理 Inbox

  
  
  