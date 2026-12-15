# 依赖清单与机械化校验说明

本仓库坚持**零第三方运行依赖（Zero External Dependencies）**，确保克隆即用、跨设备便携且无供应链风险。

## 1. 运行环境要求

| 模块 | 依赖运行环境 | 最低版本 | 第三方包 |
|---|---|---|---|
| Windows 初始化与自检（`scripts/*.ps1`） | PowerShell / Windows PowerShell | `5.1+` 或 `7.0+` | 无 |
| macOS / Linux 初始化与自检（`scripts/*.sh`） | Bash | `4.0+` | 无 |
| 全仓库机械化校验（`scripts/verify-repo.py`） | Python（仅标准库） | `3.10+` | 无 |
| 仓库版本管理 | Git | `2.30+` | 无 |
| 在线文档页（`docs/index.html`） | 任意现代浏览器 | 原生 HTML5/CSS3/ES2020 | 无构建步骤 |

## 2. 机械化校验脚本

本地或 CI 中运行以下单条命令即可完成全仓库一致性校验：

```bash
python scripts/verify-repo.py
```

校验覆盖范围：
1. `templates/root/AGENTS.md` 行数 `<= 45` 且零中英文括号；
2. `templates/root/CLAUDE.md` 包含独立裸写 `@AGENTS.md` 行（防反引号吞掉导入）；
3. `skills/*/SKILL.md` 全部包含合规 YAML Frontmatter（`name` 与 `description`）；
4. 全仓库文本文件 UTF-8 无乱码；
5. 隐私脱敏扫描（拦截本机盘符硬路径、真实用户名目录、敏感缓存路径及疑似密钥模式）；
6. `README.md` 引用的全部本地图片（PNG/SVG）与文档链接存在性核验。
