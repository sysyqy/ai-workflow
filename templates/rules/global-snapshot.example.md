# 全局快照模板（Memory Bank 总控，严格 <= 100 行）

更新时间：YYYY-MM-DD HH:MM
用途：整个工作区唯一的全局进度总览，供本地 AI 快速接力及发给网页端 AI 对齐全局。严禁写长篇流水账，每次仅用 1–3 行追加阶段成果或关键决策。

---

## 1. 主力 AI 工具分工

- **统一主工作区**：`<WORKSPACE_ROOT>`（跨电脑以该目录为根，全部 `./` 相对路径通用）。
- **主力 Coding Agent**：例如 Antigravity / Claude Code / Codex / DSH，自动读取根目录 `AGENTS.md` / `CLAUDE.md`。
- **桌面端与网页端 AI**：按 `./rules/prompt-pack.md` 复制对应口令协同。

---

## 2. 当前进行中与近期里程碑

- **工作区初始化**：YYYY-MM-DD HH:MM 完成 `AGENTS.md`、`CLAUDE.md`、`rules/` 与 `.agents/skills/` 搭建（已完成）。
- **示例进行中项目**：YYYY-MM-DD HH:MM 完成第一阶段原型，下一步推进测试与文档（进行中）。

---

## 3. 活跃项目一览表

| 分类 | 相对路径 | 简要说明 | 当前状态 |
|---|---|---|---|
| 代码仓库 | `./repos/example-app` | 示例应用仓库 | 进行中 |
| 本地项目 | `./projects/rules-governance` | 规则治理与定期体检档案 | 定期维护 |

---

## 4. 已拍板的硬决策

1. **单一真相源**：规则真相源放工作区，机器侧全局规则只放 5–6 行极简指针。
2. **改前必备份**：重要配置修改前统一备份至 `./cache/config-backup-YYYYMMDD/`。
3. **完工必自检**：每次交卷前核验根目录零杂物，重要移动当场登记 `./rules/migration-log.md`。
