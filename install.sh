#!/bin/sh
# vetkit-skills 一键安装：把 8 个 agent 体检技能装进你的 agent 技能目录。
#
# 一键（macOS/Linux）：
#   curl -fsSL https://raw.githubusercontent.com/xiaoyuzhou21/vetkit-skills/main/install.sh | sh
# 本地（已 clone / 解压 zip 后）：
#   ./install.sh [技能目录] [技能名...]     例: ./install.sh ~/.cursor/skills sendvet unpackvet
# 环境变量：VETKIT_SKILLS_DIR=目标目录  VETKIT_VERSION=v0.1.1（指定版本）
#
# 行为：下载最新 Release 的 zip + SHA256SUMS.txt，校验哈希后把
# skills/<名字> 拷进技能目录（默认：已存在的 ~/.claude/skills 与
# ~/.agents/skills 都装；都不存在则建 ~/.claude/skills）。
# 无 sudo、不联网传数据、脚本短可审计。不放心 curl|sh 就先打开看，
# 或到 Releases 手动下载 zip 解压后运行包里的 install.sh。
set -eu

REPO="xiaoyuzhou21/vetkit-skills"
ALL_SKILLS="sendvet unpackvet ingestvet mojivet svgvet allowvet descfit pipefit"

# --- 找技能源：本地包优先，否则下载 Release ---
SRC=""
SCRIPT_DIR=""
case "$0" in
  */*) SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) ;;
esac
if [ -n "$SCRIPT_DIR" ] && [ -d "$SCRIPT_DIR/skills" ]; then
  SRC="$SCRIPT_DIR/skills"
fi

TMP=""
cleanup() { [ -n "$TMP" ] && rm -rf "$TMP"; }
trap cleanup EXIT

if [ -z "$SRC" ]; then
  tag="${VETKIT_VERSION:-}"
  if [ -z "$tag" ]; then
    # 走 releases/latest 重定向解析，不吃 GitHub API 限流
    url=$(curl -fsSLI -o /dev/null -w '%{url_effective}' \
      "https://github.com/$REPO/releases/latest")
    tag=$(printf '%s' "$url" | sed -n 's|.*/tag/||p')
  fi
  [ -n "$tag" ] || { echo "解析最新版本失败，可设 VETKIT_VERSION=vX.Y.Z 重试" >&2; exit 1; }
  zip="vetkit-skills-$tag.zip"
  base="https://github.com/$REPO/releases/download/$tag"
  TMP=$(mktemp -d)
  echo "下载 $zip ($tag)…"
  curl -fsSL "$base/$zip" -o "$TMP/$zip"
  curl -fsSL "$base/SHA256SUMS.txt" -o "$TMP/SHA256SUMS.txt"
  (cd "$TMP" && grep " $zip\$" SHA256SUMS.txt | sha256sum -c - 2>/dev/null) \
    || (cd "$TMP" && grep " $zip\$" SHA256SUMS.txt | shasum -a 256 -c -) \
    || { echo "SHA256 校验失败，已中止，没有安装任何东西" >&2; exit 1; }
  echo "SHA256 校验通过。"
  mkdir -p "$TMP/unzip"
  if command -v unzip >/dev/null 2>&1; then
    unzip -q "$TMP/$zip" -d "$TMP/unzip"
  else
    python3 -m zipfile -e "$TMP/$zip" "$TMP/unzip"
  fi
  SRC=$(find "$TMP/unzip" -type d -name skills | head -n 1)
  [ -n "$SRC" ] || { echo "zip 里没找到 skills/ 目录，已中止" >&2; exit 1; }
fi

# --- 目标目录与要装的技能 ---
TARGETS=""
SKILLS=""
for arg in "$@"; do
  case " $ALL_SKILLS " in
    *" $arg "*) SKILLS="$SKILLS $arg" ;;
    *) TARGETS="$TARGETS $arg" ;;
  esac
done
[ -n "$SKILLS" ] || SKILLS=" $ALL_SKILLS"
if [ -n "${VETKIT_SKILLS_DIR:-}" ]; then
  TARGETS=" $VETKIT_SKILLS_DIR"
elif [ -z "$TARGETS" ]; then
  [ -d "$HOME/.claude" ] && TARGETS="$TARGETS $HOME/.claude/skills"
  [ -d "$HOME/.agents" ] && TARGETS="$TARGETS $HOME/.agents/skills"
  [ -n "$TARGETS" ] || TARGETS=" $HOME/.claude/skills"
fi

for dest_root in $TARGETS; do
  mkdir -p "$dest_root"
  for skill in $SKILLS; do
    [ -f "$SRC/$skill/SKILL.md" ] || { echo "源里没有技能 $skill，已中止" >&2; exit 1; }
    rm -rf "$dest_root/$skill"
    cp -R "$SRC/$skill" "$dest_root/$skill"
    test -f "$dest_root/$skill/SKILL.md"
    echo "已安装 $skill -> $dest_root/$skill"
  done
done
echo "完成。重启/新开 agent 会话后技能生效；技能对应的 CLI 本体另装（见 README「安装 CLI 本体」）。"
