#!/usr/bin/env bash
# 把仓库 src/ 下的技能源同步到各 agent 的技能加载目录。
# 用法：
#   bash sync-skill.sh                       同步到本机已存在的常见技能目录
#   bash sync-skill.sh <技能目录> [更多目录]  只同步到指定目录（传技能根目录，不含技能名）
# 在任意目录执行均可，源路径按脚本自身位置推导。
# 同步为镜像语义：目标目录中不存在于 src/ 的遗留文件会被清理。
# Windows 下请用 Git Bash 执行（系统自带的 bash 可能指向未安装发行版的 WSL）：
#   & "C:\Program Files\Git\bin\bash.exe" sync-skill.sh
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_NAME="vibecoding-idea-skill"
SRC="$SCRIPT_DIR/src"
HOME_DIR="${USERPROFILE:-$HOME}"

[ -d "$SRC" ] || { echo "源目录不存在：$SRC"; exit 1; }

TARGETS=()
if [ "$#" -gt 0 ]; then
  TARGETS=("$@")
else
  CANDIDATES=(
    "$HOME_DIR/.workbuddy/skills"
    "$HOME_DIR/.trae/skills"
    "$HOME_DIR/.agents/skills"
    "$HOME_DIR/.claude/skills"
    "$HOME_DIR/.codex/skills"
    "$HOME_DIR/.cursor/skills"
  )
  for dir in "${CANDIDATES[@]}"; do
    if [ -d "$dir" ]; then
      TARGETS+=("$dir")
    else
      echo "跳过（目录不存在）: $dir"
    fi
  done
fi

[ "${#TARGETS[@]}" -gt 0 ] || { echo "未找到技能目录，请显式传入目标技能根目录。"; exit 1; }

echo "源: $SRC"
echo

FAILED=0
for target in "${TARGETS[@]}"; do
  DST="$target/$SKILL_NAME"
  mkdir -p "$DST"

  if ! cp -rp "$SRC"/. "$DST"/; then
    echo "复制失败: $DST"
    FAILED=1
    continue
  fi

  # 清理 src/ 中已删除或改名后遗留在目标目录的文件与空目录
  while IFS= read -r -d '' f; do
    rel="${f#"$DST"/}"
    [ -f "$SRC/$rel" ] || rm -f "$f"
  done < <(find "$DST" -type f -print0)

  while IFS= read -r -d '' d; do
    [ "$d" = "$DST" ] || rmdir "$d" 2>/dev/null
  done < <(find "$DST" -depth -type d -print0)

  if diff -rq "$SRC" "$DST" > /dev/null; then
    n=$(find "$SRC" -type f | wc -l | tr -d ' ')
    echo "已同步: $DST（$n 个文件，校验一致）"
  else
    echo "校验失败: $DST"
    diff -rq "$SRC" "$DST"
    FAILED=1
  fi
done

echo
if [ "$FAILED" -eq 0 ]; then
  echo "全部目标同步完成。"
else
  echo "存在同步失败的目标，见上方输出。"
fi
echo "提示: 已打开的会话不会重新加载技能内容，需新开会话生效。"
exit "$FAILED"
