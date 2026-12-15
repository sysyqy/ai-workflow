# 初始化与多工具接入指南

本指南说明如何从零初始化本地工作区，并将 **Antigravity、Claude Code、Codex CLI、Cursor、DSH、WorkBuddy、豆包与网页端 AI** 接入同一套规则体系。

---

## 1. 初始化本地工作区（AI 一句话部署 / 手动脚本二选一）

### 方式 A：发给你的 Coding Agent 自动部署（最省事）

直接将以下内容发给 Antigravity、Claude Code、Codex CLI、Cursor、DSH 或 WorkBuddy，AI 会按 `skills/deploy-ai-workflow/SKILL.md` 先给部署方案与备份清单，经你回复“执行”后自动部署全部规则、3 个便携技能（含 `apple-design`、`handoff-and-audit`）、新建项目/合规自检脚本与机器侧薄指针：

```text
请读取 https://github.com/sysyqy/ai-workflow（特别是 skills/deploy-ai-workflow/SKILL.md），帮我在本机部署这套多 AI 统一工作区：
1. 主工作区路径：D:\ai-workspace（macOS/Linux 改为 ~/ai-workspace）
2. 禁止 AI 访问目录：个人相册、备份盘、系统敏感应用目录
3. 我正在使用的工具：Antigravity / Claude Code / Codex CLI / DSH / 豆包
4. 请一并部署全部便携技能（handoff-and-audit、apple-design）与配套脚本（new-project、audit-workspace）。
请先列出完整路径与备份方案并停下等我回复“执行”，批准后再部署并运行 audit-workspace 逐条举证验收。
```

### 方式 B：手动运行跨平台初始化脚本

选择一个用于长期集中存放 AI 项目的根目录（推荐使用纯英文路径，如 `D:\ai-workspace` 或 `~/ai-workspace`，亦可置于移动硬盘实现跨电脑便携）：

### Windows（PowerShell）

```powershell
git clone https://github.com/sysyqy/ai-workflow.git
cd ai-workflow
.\scripts\init-workspace.ps1 -TargetDir "D:\ai-workspace"
& "D:\ai-workspace\scripts\audit-workspace.ps1"
```

### macOS / Linux

```bash
git clone https://github.com/sysyqy/ai-workflow.git
cd ai-workflow
chmod +x ./scripts/init-workspace.sh
./scripts/init-workspace.sh ~/ai-workspace
~/ai-workspace/scripts/audit-workspace.sh
```

> [!TIP]
> 脚手架具有幂等性，默认跳过已存在文件，并自动把全套规则、3 个便携技能（`handoff-and-audit` / `apple-design` / `deploy-ai-workflow`）以及 `scripts/new-project.*`、`scripts/audit-workspace.*` 一并部署到位。以后新建子项目直接跑 `.\scripts\new-project.ps1 -Name my-tool -Type project` 即可。

---

## 2. 配置目录访问边界

打开 `<你的工作区>/rules/preferences.md`，将第 1 节中的 `<PROTECTED_DIRS>` 替换为本机禁止 AI 触碰的目录，例如：

```markdown
- `D:\PersonalPhotos`、`D:\Backups` 与系统敏感应用目录均属绝对禁区，严禁触碰、扫描或读写。
```

---

## 3. 接入各 AI 客户端

> 核心原则：**规则真相源留在工作区，机器侧全局配置仅放 5–6 行薄指针**。避免在多工具全局配置中复制规则正文，防止版本漂移与常驻 Token 膨胀。

### 1. Antigravity
1. 直接将 `<你的工作区>` 作为根目录打开，根目录 `AGENTS.md` 与 `.agents/skills/` 会自动发现并生效。
2. 可选：复制 `rules/prompt-pack.md` 第 4.1 节至 `~/.gemini/config/rules/ai-workspace-root.md`，确保未打开主工作区时仍有红线兜底。

### 2. Claude Code
1. 根目录已内置 `CLAUDE.md`，第 3 行**独立裸写 `@AGENTS.md`**（切勿使用反引号包裹，否则解析器会静默忽略）。
2. 可选：复制 `rules/prompt-pack.md` 第 4.5 节至 `~/.claude/CLAUDE.md`。

### 3. OpenAI Codex CLI
1. 在 `<你的工作区>` 启动 `codex`，自动发现根目录 `AGENTS.md`。
2. 可选：复制 `rules/prompt-pack.md` 第 4.4 节至 `~/.codex/AGENTS.md`。

### 4. DSH / WorkBuddy
- **DSH**：复制 `rules/prompt-pack.md` 第 4.2 节至 `~/.dsh/AGENTS.md`（严禁触碰软件内置插件与主题目录）。
- **WorkBuddy**：工作区自动读取 `AGENTS.md`；如需跨工作区生效，将第 4.3 节粘入自定义指令。

### 5. 豆包（本地电脑模式）
- 豆包不自动注入 `AGENTS.md`。复制 `rules/prompt-pack.md` 第 1 节覆盖客户端 **「我的技能」** 口令框即可。

### 6. ChatGPT / Gemini / Claude / DeepSeek 网页端
- 复制 `rules/prompt-pack.md` 第 2 节至 Custom Instructions、Project System Prompt 或新对话首条消息。

---

## 4. 日常协作与任务闭环

### 常规问答与单文件小改
- **概念问答与方案讨论（L0）**：直接提问，AI 免读档直接给出简明结论，禁止自动写入规则。
- **单文件非破坏小改（L1）**：明确指出目标文件与修改内容，AI 先用一句话说明修改点再执行并自检。

### 复杂需求与跨文件变更（四步工程闭环）

```text
1. 需求对齐   →  /grill-me 梳理需求边界（或指示“先逐项对齐关键分歧再出计划”）
2. 计划挂起   →  AI 输出完整路径、改动点、备份方案与验收标准后【强制挂起】
3. 批准执行   →  回复“执行”或 /goal 按已批准计划执行，逐条举证验收后才结束
4. 受控沉淀   →  确有复用价值时，主动发 /learn 或“记住：xxx”，先提案经确认后写入
```

### 跨客户端交接与长会话状态外置
- **轻量交接**：在原会话发送 **“出交接块”**，AI 按模板输出 5 行固定状态，粘贴至新会话即可继续。
- **重型任务换窗**：阶段完工或日志堆积时，让 AI 将结构化状态写入当前项目 `plans/handoff.md`，新会话发送 `rules/prompt-pack.md` 第 3 节接手口令即可低上下文开销恢复进度。

### 定期配置审计
- 每月或大改工作流后，新开会话执行：
  `/grill-me 按 ./rules/templates/rules-audit-prompt.md 执行全 AI 规则体检与优化`
- AI 将只读核查规则文件、机器侧指针与项目清单，输出差异清单，经审批后统一收敛更新。

---

## 常见问题（FAQ）

<details>
<summary><strong>Q1：为什么要求根目录 AGENTS.md 控制在 45 行以内且零括号？</strong></summary>

1. `AGENTS.md` 每轮会话均常驻系统提示词。实测 23 行能显著压低每轮常驻开销，同时为 Codex `32 KiB` 合并上限留足安全余量。
2. 零括号约束促使维护者将补充说明和长流程拆入按需文档（`unified-workflow.md`）或按需技能（`.agents/skills/`），保持常驻规则简洁明确。
</details>

<details>
<summary><strong>Q2：为什么不在各工具全局设置里保存完整规则？</strong></summary>

在多款工具全局配置中重复维护长正文会导致版本漂移与条款冲突。机器侧仅保留 5–6 行薄指针，所有正文收敛至单一工作区，维护点从 N 处降至 1 处。
</details>

<details>
<summary><strong>Q3：日常本地自用会不会误把私人项目上传到 GitHub？</strong></summary>

不会。工作区默认仅作本地或移动盘长期使用；只有位于 `repos/` 且你主动 `git push` 的独立仓库才会上传，`projects/`、`rules/`、`cache/private/` 始终保留在本地。
</details>
