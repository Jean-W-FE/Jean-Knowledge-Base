#!/bin/bash
# 执行： chmod +x _scripts/daily-kb-review.sh

codex exec "
请根据 AGENTS.md 执行每日知识库维护：

1. 扫描 00_Inbox。
2. 整理新增内容。
3. 更新相关 MOC。
4. 生成今日知识库维护报告。
5. 不要删除任何文件。
6. 所有不确定事项写入 _codex/reports/needs-review.md。
"