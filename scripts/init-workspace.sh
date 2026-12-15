#!/usr/bin/env bash
# 一键初始化标准多 AI 统一工作区骨架（macOS / Linux）
# 用法：./scripts/init-workspace.sh ~/ai-workspace [--force]

set -euo pipefail

if [ $# -lt 1 ]; then
  echo "用法: $0 <目标工作区目录> [--force]"
  exit 1
fi

TARGET_RAW="$1"
FORCE="false"
if [ "${2:-}" = "--force" ]; then
  FORCE="true"
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

mkdir -p "$TARGET_RAW"
TARGET_DIR="$(cd "$TARGET_RAW" && pwd)"

echo ">>> 初始化多 AI 统一工作区：$TARGET_DIR"

mkdir -p \
  "$TARGET_DIR/repos" \
  "$TARGET_DIR/projects" \
  "$TARGET_DIR/rules/templates" \
  "$TARGET_DIR/scripts" \
  "$TARGET_DIR/cache/private" \
  "$TARGET_DIR/.agents/skills/handoff-and-audit" \
  "$TARGET_DIR/.agents/skills/apple-design" \
  "$TARGET_DIR/.agents/skills/deploy-ai-workflow"

CREATED=0
SKIPPED=0

copy_file() {
  local src_rel="$1"
  local dst_rel="$2"
  local replace_root="$3"
  local src_path="$REPO_ROOT/$src_rel"
  local dst_path="$TARGET_DIR/$dst_rel"

  if [ -f "$dst_path" ] && [ "$FORCE" != "true" ]; then
    echo "  [跳过已存在] $dst_rel"
    SKIPPED=$((SKIPPED + 1))
    return
  fi

  if [ "$replace_root" = "true" ]; then
    python3 - "$src_path" "$dst_path" "$TARGET_DIR" <<'PY'
import sys
src, dst, target = sys.argv[1], sys.argv[2], sys.argv[3]
with open(src, "r", encoding="utf-8") as f:
    text = f.read()
text = text.replace("<WORKSPACE_ROOT>", target)
with open(dst, "w", encoding="utf-8", newline="\n") as f:
    f.write(text)
PY
  else
    cp "$src_path" "$dst_path"
  fi

  echo "  [已写入]     $dst_rel"
  CREATED=$((CREATED + 1))
}

copy_file "templates/root/AGENTS.md"                   "AGENTS.md"                                    "false"
copy_file "templates/root/CLAUDE.md"                   "CLAUDE.md"                                    "false"
copy_file "workflows/unified-workflow.md"              "rules/unified-workflow.md"                    "false"
copy_file "prompts/prompt-pack.md"                     "rules/prompt-pack.md"                         "true"
copy_file "templates/rules/preferences.example.md"     "rules/preferences.md"                         "true"
copy_file "templates/rules/workspace-map.example.md"   "rules/workspace-map.md"                       "true"
copy_file "templates/rules/global-snapshot.example.md" "rules/global-snapshot.md"                     "true"
copy_file "templates/rules/pitfalls.example.md"        "rules/pitfalls.md"                            "true"
copy_file "templates/rules/migration-log.example.md"   "rules/migration-log.md"                       "true"
copy_file "templates/docs/project-skeleton.md"         "rules/templates/project-skeleton.md"          "true"
copy_file "templates/docs/execution-plan.md"           "rules/templates/execution-plan.md"            "false"
copy_file "templates/docs/handoff-block.md"            "rules/templates/handoff-block.md"             "false"
copy_file "templates/docs/troubleshooting-prompt.md"   "rules/templates/troubleshooting-prompt.md"    "false"
copy_file "templates/docs/rules-audit-prompt.md"       "rules/templates/rules-audit-prompt.md"        "true"
copy_file "skills/handoff-and-audit/SKILL.md"          ".agents/skills/handoff-and-audit/SKILL.md"    "true"
copy_file "skills/apple-design/SKILL.md"               ".agents/skills/apple-design/SKILL.md"         "false"
copy_file "skills/deploy-ai-workflow/SKILL.md"         ".agents/skills/deploy-ai-workflow/SKILL.md"   "false"
copy_file "scripts/new-project.sh"                     "scripts/new-project.sh"                       "false"
copy_file "scripts/audit-workspace.sh"                 "scripts/audit-workspace.sh"                   "false"

chmod +x "$TARGET_DIR/scripts/new-project.sh" "$TARGET_DIR/scripts/audit-workspace.sh" 2>/dev/null || true

if [ ! -f "$TARGET_DIR/cache/private/.gitignore" ] || [ "$FORCE" = "true" ]; then
  printf "*\n!.gitignore\n" > "$TARGET_DIR/cache/private/.gitignore"
fi

echo ""
echo ">>> 完成！新建/更新 $CREATED 个文件，跳过 $SKIPPED 个已有文件。"
echo "内置已部署：3 个便携技能（handoff-and-audit / apple-design / deploy-ai-workflow）+ 2 个配套脚本（new-project / audit-workspace）。"
echo "下一步建议："
echo "  1. 运行 $TARGET_DIR/scripts/audit-workspace.sh 验证全部规则红线与编码。"
echo "  2. 编辑 $TARGET_DIR/rules/preferences.md，替换 <PROTECTED_DIRS>。"
echo "  3. 直接以 $TARGET_DIR 作为工作区根目录打开你的 AI 编辑器。"
