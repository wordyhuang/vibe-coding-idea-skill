#!/usr/bin/env bash
# 把仓库 src/ 下的技能源同步到各 agent 的技能加载目录。
# 用法：
#   bash sync-skill.sh                       同步到本机已存在的常见技能目录
#   bash sync-skill.sh <技能目录> [更多目录]  只同步到指定目录（传技能根目录，不含技能名）
# 在任意目录执行均可，源路径按脚本自身位置推导。
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_NAME="vibecoding-idea-skill"
SRC="$SCRIPT_DIR/src"
HOME_DIR="${USERPROFILE:-$HOME}"

[ -d "$SRC" ] || { echo "源目录不存在：$SRC"; exit 1; }

TARGETS=()
if [ "$#" -gt 0 ]; then
  TARGETS=("$@")
else
  for dir in \
    "$HOME_DIR/.workbuddy/skills" \
    "$HOME_DIR/.trae/skills" \
    "$HOME_DIR/.agents/skills" \
    "$HOME_DIR/.claude/skills" \
    "$HOME_DIR/.codex/skills" \
    "$HOME_DIR/.cursor/skills"; do
    [ -d "$dir" ] && TARGETS+=("$dir")
  done
fi

[ "${#TARGETS[@]}" -gt 0 ] || { echo "未找到技能目录，请显式传入目标技能根目录。"; exit 1; }

echo "源: $SRC"
echo

for target in "${TARGETS[@]}"; do
  DST="$target/$SKILL_NAME"
  mkdir -p "$DST"
  cp -rp "$SRC"/. "$DST"/

  if diff -rq "$SRC" "$DST" > /dev/null; then
    n=$(find "$SRC" -type f | wc -l | tr -d ' ')
    echo "已同步: $DST（$n 个文件，校验一致）"
  else
    echo "校验失败: $DST"
    diff -rq "$SRC" "$DST"
    exit 1
  fi
done

echo
echo "提示: 已打开的会话不会重新加载技能内容，需新开会话生效。"
