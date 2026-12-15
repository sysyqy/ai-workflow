---
name: deploy-ai-workflow
description: >-
  当用户希望把 ai-workflow 仓库的整套规则、便携技能、脚手架与机器侧薄指针自动部署到本地电脑时激活。严格遵循“先询问路径与禁区 → 改前备份 → 运行初始化脚本 → 按需写入机器侧指针 → 自检举证验收”。
---

# AI Workflow 一键自部署 SOP（供任意 Coding Agent 执行）

当你收到用户发来的 `ai-workflow` 仓库地址与部署指令时，严格按以下 5 步安全落地，严禁不打招呼直接覆盖用户现有配置：

## 1. 收集 3 项必要参数（若用户已在消息里提供则不重复问）
1. **主工作区目录 `<WORKSPACE_ROOT>`**：如 Windows `D:\ai-workspace` 或 macOS/Linux `~/ai-workspace`。
2. **禁止 AI 访问的个人目录 `<PROTECTED_DIRS>`**：如个人相册、备份盘、特定软件目录。
3. **正在使用的 AI 工具列表**：如 Antigravity / Claude Code / Codex CLI / Cursor / DSH / WorkBuddy / 豆包 / 网页端。

## 2. 输出部署计划并停下等确认
- 列出拟创建的目录、脚本执行命令、以及即将修改/新建的机器侧指针完整路径（如有旧文件先备份至 `<WORKSPACE_ROOT>/cache/config-backup-YYYYMMDD/`）。
- 强制停住，等用户回复“执行”或“同意”后再动手。

## 3. 执行初始化脚手架（幂等不覆盖）
- Windows：`.\scripts\init-workspace.ps1 -TargetDir "<WORKSPACE_ROOT>"`
- macOS / Linux：`./scripts/init-workspace.sh "<WORKSPACE_ROOT>"`
- 脚本会自动落盘 `AGENTS.md`、`CLAUDE.md`、`rules/` 全部模板、`scripts/`（含新建项目与根目录自检脚本）及全部便携技能（`handoff-and-audit`、`apple-design`）。

## 4. 填写禁区并按需写入机器侧 5–6 行薄指针
- 将用户指定的 `<PROTECTED_DIRS>` 填入 `<WORKSPACE_ROOT>/rules/preferences.md` 与 `rules/prompt-pack.md`。
- 仅针对用户勾选的自动加载工具写入对应薄指针（严禁触碰软件内置插件或主题目录）：
  - Antigravity：`~/.gemini/config/rules/ai-workspace-root.md`
  - Claude Code：`~/.claude/CLAUDE.md`
  - Codex CLI：`~/.codex/AGENTS.md`
  - DSH：`~/.dsh/AGENTS.md`
- 豆包与网页端不支持自动写配置，输出最终定制文本供用户一键粘贴。

## 5. 运行自检脚本并逐条举证验收
- 运行 `<WORKSPACE_ROOT>/scripts/audit-workspace.ps1`（或 `.sh`），核验：
  - 根目录仅留白名单项
  - `AGENTS.md` ≤ 45 行且零括号
  - `CLAUDE.md` 独立一行裸写 `@AGENTS.md`
  - 全部技能 `SKILL.md` 与 UTF-8 编码完好
- 全部通过后再向用户汇报交付结果与手动粘贴项。
