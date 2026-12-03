#!/usr/bin/env bash
# 把工作区内的技能主副本同步到 WorkBuddy 用户级加载目录。
# 用法：bash sync-skill.sh   （在任意目录执行均可，位置按脚本自身所在目录推导）
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$SCRIPT_DIR/.workbuddy/skills/vibecoding-idea-skill"
DST="${USERPROFILE:-$HOME}/.workbuddy/skills/vibecoding-idea-skill"

[ -d "$SRC" ] || { echo "源目录不存在：$SRC"; exit 1; }
[ -d "$DST" ] || { echo "目标目录不存在：$DST"; exit 1; }

echo "源  : $SRC"
echo "目标: $DST"
echo

cp -rp "$SRC"/. "$DST"/
echo "已覆盖。"

if diff -rq "$SRC" "$DST" > /dev/null; then
  n=$(find "$SRC" -type f | wc -l | tr -d ' ')
  echo "校验通过：两侧 $n 个文件内容一致。"
else
  echo "校验失败，存在差异："
  diff -rq "$SRC" "$DST"
  exit 1
fi

echo
echo "提示：已打开的会话不会重新加载技能内容，需新开会话生效。"
