<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/banner-dark.png">
  <source media="(prefers-color-scheme: light)" srcset="assets/banner-light.png">
  <img alt="AI Workflow 多 AI 统一工作区配置" src="assets/banner-light.png">
</picture>

<br/>

<h1>AI Workflow</h1>

<p>一份本地规则，管好你所有的 AI 编程助手</p>

[在线交互文档](https://sysyqy.github.io/ai-workflow/) | [3 分钟上手](#-3-分钟上手) | [设计思路](#-为什么这样设计) | [依赖说明](./docs/dependencies.md)

</div>

---

## 这套工作流解决什么问题？

同时使用多个 AI 编程工具（Antigravity、Claude Code、Codex CLI、Cursor、DSH、WorkBuddy、豆包）时，最常见三个麻烦：**每个软件都要重复抄提示词、AI 动不动擅自改一堆文件、聊久了上下文爆掉且换工具就失忆**。

这套工作区模板用 4 个简单机制把问题压住：

- **改动前强制刹车（L0 到 L3 分级）**：日常问答直接回复；单文件小改先说一句再改；涉及改配置、删目录或多文件重构时，必须先列出修改范围和备份方式并停下来等确认。
- **改一处规则，全工具生效**：核心主规则压到 `23` 行（`AGENTS.md`），各个工具自己的全局配置只放 `5–6` 行路径指针；长流程拆进按需加载的 `SKILL.md`（不用时不占上下文，也保住 Prompt Caching 命中率）。
- **相对路径随盘带走**：全部采用 `./` 相对路径，装进移动硬盘换到另一台电脑插上就能继续用，交接块一贴就能跨 AI 接力。
- **脚本兜底，不靠模型自觉**：仓库内置工作区自检、新建项目脚手架与 GitHub Actions CI，每次收尾自动核查根目录整洁、UTF-8 编码与隐私文件隔离。

---

## 为什么这样设计

这套组织方式和目前主流 Agent 工具的开放标准是一致的：

| 机制 | 行业标准与共识 | 本仓库的实现 |
|---|---|---|
| `AGENTS.md` | Codex、Cursor、Google 等工具原生读取的项目级入口 | 控制在 `23` 行（硬上限 `45` 行），`CLAUDE.md` 直接一行 `@AGENTS.md` 引用 |
| `SKILL.md` | 按需触发的渐进式技能目录，避免常驻系统提示词臃肿 | 内置 `handoff-and-audit`、`apple-design`、`deploy-ai-workflow` 三个通用技能 |
| 缓存友好 | 保持前缀稳定，动态流水账外置以维持 Prompt Caching 命中 | 任务过程中不改常驻规则，进度单独写入 `PROGRESS.md` |
| 确定性校验 | 能用确定脚本检查的事项不交给大模型口头承诺 | 提供 `scripts/verify-repo.py` 与 `.github/workflows/ci-audit.yml` |

---

## 省了多少上下文 & 三层结构

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/metrics-convergence-dark.png">
  <source media="(prefers-color-scheme: light)" srcset="assets/metrics-convergence.png">
  <img alt="常驻上下文收敛对比" src="assets/metrics-convergence.png">
</picture>

<br/>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/architecture-dark.png">
  <source media="(prefers-color-scheme: light)" srcset="assets/architecture-light.png">
  <img alt="三层配置解耦架构图" src="assets/architecture-light.png">
</picture>

</div>

1. **第一层（工作区根目录）**：`AGENTS.md`（23 行）与 `CLAUDE.md`（裸写 `@AGENTS.md`）。
2. **第二层（各工具薄指针）**：各 AI 客户端全局配置里仅保留几行指针；网页端 AI 从 `prompts/prompt-pack.md` 复制口令。
3. **第三层（按需规则与技能）**：详细规范放 `rules/`，技能放 `.agents/skills/`，个人工作项目与隐私数据分开存放。

---

## 3 分钟上手

### 方式一：发给你的 AI 让它自己装

把下面这段话直接发给 Antigravity、Claude Code、Codex、Cursor、DSH 或 WorkBuddy：

```text
请读取 https://github.com/sysyqy/ai-workflow 里的 skills/deploy-ai-workflow/SKILL.md，帮我在本机部署这套多 AI 工作区：
1. 工作区目录：D:\ai-workspace
2. 禁止 AI 碰的目录：个人相册、备份盘、系统敏感目录
3. 我在用的工具：Antigravity / Claude Code / Codex CLI / DSH / 豆包
动手前先列路径与备份方案等我回复“执行”，装完跑一遍自检脚本验收。
```

### 方式二：命令行手动初始化

```powershell
# Windows (PowerShell)
git clone https://github.com/sysyqy/ai-workflow.git
cd ai-workflow
.\scripts\init-workspace.ps1 -TargetDir "D:\ai-workspace"
& "D:\ai-workspace\scripts\audit-workspace.ps1"
```

```bash
# macOS / Linux
git clone https://github.com/sysyqy/ai-workflow.git
cd ai-workflow
chmod +x ./scripts/init-workspace.sh
./scripts/init-workspace.sh ~/ai-workspace
~/ai-workspace/scripts/audit-workspace.sh
```

> 使用时请直接将整个工作区根目录作为项目在 AI 编辑器中打开，确保根目录 `AGENTS.md` 与技能目录被正确加载。完整说明见 [docs/quickstart.md](./docs/quickstart.md)。

---

<details>
<summary><strong>分工具接入细节与常见坑</strong></summary>

- **Antigravity**：打开工作区根目录即可自动识别；可选将 `prompts/prompt-pack.md` 第 4.1 节写入全局规则文件。
- **Claude Code**：根目录 `CLAUDE.md` 必须独立一行裸写 `@AGENTS.md`，不要加反引号。
- **Codex CLI**：在工作区根目录启动即可自动读取；`AGENTS.md` 控制在 45 行以内，避免截断。
- **DSH / WorkBuddy / 网页端 AI**：直接复制 `prompts/prompt-pack.md` 对应章节即可。

</details>

<details>
<summary><strong>仓库目录说明</strong></summary>

| 路径 | 用途 |
|---|---|
| [`templates/root/`](./templates/root/) | 脱敏通用版 `AGENTS.md`（23 行）与 `CLAUDE.md` |
| [`workflows/unified-workflow.md`](./workflows/unified-workflow.md) | 人机共用标准流程 |
| [`prompts/prompt-pack.md`](./prompts/prompt-pack.md) | 各工具薄指针与网页端 AI 口令合集 |
| [`skills/`](./skills/) | 三个可复用技能（`handoff-and-audit`、`apple-design`、`deploy-ai-workflow`） |
| [`scripts/`](./scripts/) | 初始化脚本与校验工具（`verify-repo.py` 等） |
| [`docs/`](./docs/) | 在线交互页（`index.html`）、图文教程（`quickstart.md`）与依赖说明（`dependencies.md`） |

</details>

---

本仓库仅包含通用工作区模板，不含任何个人隐私信息，基于 [MIT License](./LICENSE) 开源。
