#!/usr/bin/env bash
# 完工前工作区根目录与规则硬指标一键自检脚本（macOS / Linux）
# 用法：./scripts/audit-workspace.sh [workspace-root]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WS_ROOT="${1:-$(cd "$SCRIPT_DIR/.." && pwd)}"
FAILURES=0

echo ">>> 工作区合规自检：$WS_ROOT"

# 1. AGENTS.md 行数与零括号检查
if [ -f "$WS_ROOT/AGENTS.md" ]; then
  LINES=$(wc -l < "$WS_ROOT/AGENTS.md" | tr -d ' ')
  PARENS=$(python3 -c 'import re,sys; t=open(sys.argv[1],encoding="utf-8").read(); print(len(re.findall(r"[()（）]",t)))' "$WS_ROOT/AGENTS.md")
  if [ "$LINES" -le 45 ] && [ "$PARENS" -eq 0 ]; then
    echo "  [PASS] AGENTS.md：$LINES/45 行，零括号"
  else
    echo "  [FAIL] AGENTS.md：lines=$LINES (上限 45), parens=$PARENS (应为 0)"
    FAILURES=$((FAILURES + 1))
  fi
else
  echo "  [FAIL] 缺少根目录 AGENTS.md"
  FAILURES=$((FAILURES + 1))
fi

# 2. CLAUDE.md 独立裸写 @AGENTS.md 检查
if [ -f "$WS_ROOT/CLAUDE.md" ]; then
  CLINES=$(wc -l < "$WS_ROOT/CLAUDE.md" | tr -d ' ')
  if grep -qx '@AGENTS.md' "$WS_ROOT/CLAUDE.md" && [ "$CLINES" -le 10 ]; then
    echo "  [PASS] CLAUDE.md：独立裸写 @AGENTS.md（$CLINES/10 行）"
  else
    echo "  [FAIL] CLAUDE.md：未检测到独立一行裸写 @AGENTS.md 或超过 10 行"
    FAILURES=$((FAILURES + 1))
  fi
else
  echo "  [FAIL] 缺少根目录 CLAUDE.md"
  FAILURES=$((FAILURES + 1))
fi

# 3. 便携技能检查
SKILL_COUNT=$(find "$WS_ROOT/.agents/skills" -name 'SKILL.md' 2>/dev/null | wc -l | tr -d ' ')
if [ "$SKILL_COUNT" -ge 1 ]; then
  echo "  [PASS] 便携按需技能就绪：$SKILL_COUNT 个"
else
  echo "  [FAIL] 未在 .agents/skills/ 中发现 SKILL.md"
  FAILURES=$((FAILURES + 1))
fi

echo ""
if [ "$FAILURES" -eq 0 ]; then
  echo ">>> 全部自检通过（0 异常）。"
  exit 0
else
  echo ">>> 发现 $FAILURES 项未通过，请修复后再交付。"
  exit 1
fi
