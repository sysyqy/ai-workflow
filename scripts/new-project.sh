#!/usr/bin/env bash
# 一键新建符合纯英文四件套规范的新项目（macOS / Linux）
# 用法：./scripts/new-project.sh <project-name> [project|repo] [workspace-root]

set -euo pipefail

if [ $# -lt 1 ]; then
  echo "用法: $0 <project-name> [project|repo] [workspace-root]"
  exit 1
fi

NAME="$1"
TYPE="${2:-project}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WS_ROOT="${3:-$(cd "$SCRIPT_DIR/.." && pwd)}"

if [[ ! "$NAME" =~ ^[a-z0-9][a-z0-9_-]*$ ]]; then
  echo "错误：项目名必须为纯英文小写字母、数字、短横线或下划线（例如 log-analyzer）。"
  exit 1
fi

if [ "$TYPE" = "repo" ]; then
  TARGET="$WS_ROOT/repos/$NAME"
else
  TARGET="$WS_ROOT/projects/$NAME"
fi

if [ -d "$TARGET" ]; then
  echo "错误：目标项目已存在：$TARGET"
  exit 1
fi

mkdir -p "$TARGET"/{src,plans,docs,reports,archive}
NOW="$(date '+%Y-%m-%d %H:%M')"

cat > "$TARGET/README.md" <<EOF
# $NAME

一句话说明项目定位与使用边界。

## 目录导览

- \`README.md\`：项目定位、快速启动与目录说明
- \`PROGRESS.md\`：精确到 \`YYYY-MM-DD HH:MM\` 的阶段推进记录（单次 <= 5 行）
- \`ISSUES.md\`：Bug、异常与修复闭环台账
- \`.gitignore\`：数据、日志、密钥与临时产物隔离规则
- \`src/\`：核心源码脚本
- \`plans/\`：执行计划与阶段交接单（\`handoff.md\`）
- \`docs/\`：架构与接口说明文档
- \`reports/\`：带日期正式交付报告
- \`archive/\`：历史旧档与淘汰稿
EOF

cat > "$TARGET/PROGRESS.md" <<EOF
# PROGRESS

- $NOW：使用 \`new-project.sh\` 初始化 \`$NAME\` 纯英文四件套标准骨架。
EOF

cat > "$TARGET/ISSUES.md" <<'EOF'
# ISSUES

| ID | 提出时间 | 类别 | 现象与复现步骤 | 处置方案 / 根因 | 状态 |
|---|---|---|---|---|---|
EOF

cat > "$TARGET/.gitignore" <<'EOF'
data/
logs/
exports/
*.db
*.sqlite
*.csv
*.xlsx
*.jsonl
.env
.env.*
*secret*
*key*.json
.venv/
__pycache__/
*.pyc
.DS_Store
Thumbs.db
EOF

echo ">>> 已创建标准项目：$TARGET"
echo "提示：别忘了在 rules/workspace-map.md 与 rules/global-snapshot.md 中登记本项目。"
