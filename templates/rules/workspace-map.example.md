# 工作区总地图模板（workspace-map.md）

> 复制本文件到 `<WORKSPACE_ROOT>/rules/workspace-map.md`，按你的实际目录登记项目。本文件是人机共用的唯一导航地图。

## 1. 根目录结构（仅留白名单项）

```text
<WORKSPACE_ROOT>/
├── AGENTS.md              # 统一硬规则（<= 45 行、零括号）
├── CLAUDE.md              # Claude Code 入口（独立一行裸写 @AGENTS.md）
├── .agents/               # 便携按需技能目录（skills/*/SKILL.md）
├── repos/                 # 开源或含 .git 的代码仓库（不分 AI 工具）
├── projects/              # 本地自用工具、脚本、整理与分析项目
├── rules/                 # 本目录：工作流、快照、偏好、避坑、提示词包与模板
├── scripts/               # 工作区配套脚手架（new-project 新建项目、audit-workspace 合规自检）
└── cache/                 # 配置备份（config-backup-YYYYMMDD/）、会话缓存与高隐私隔离区
```

## 2. 目录归属原则

- **按用途落盘，不分 AI 工具**：不管今天用的是 Antigravity、Claude Code、Codex、Cursor、DSH 还是豆包，代码仓库一律进 `./repos/`，日常工具与分析项目一律进 `./projects/`。
- **成果与缓存彻底分离**：最终成果文档、脚本、报告严禁留在 `./cache/` 或工具临时会话目录。
- **高隐私隔离区**：涉及个人敏感数据的离线分析目录统一隔离在 `./cache/private/` 下，并配置独立 `.gitignore` 与局部 `AGENTS.md`，严禁未点名扫描或上传任何公开仓库。

## 3. 活跃项目登记表（按需维护）

| 分类 | 相对路径 | 简要说明 | 当前状态 |
|---|---|---|---|
| 代码仓库 | `./repos/example-repo` | 示例开源项目 | 进行中 |
| 本地工具 | `./projects/example-tool` | 示例自动化脚本项目 | 已完成 |

## 4. 提示词与指针入口

所有手动粘贴口令与各 AI 工具机器侧极简指针统一维护在 `./rules/prompt-pack.md`，避免多处复制产生版本漂移。
