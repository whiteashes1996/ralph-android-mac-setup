#!/usr/bin/env bash
# Ralph-style Android environment setup loop for macOS
# Feeds the same PROMPT to cursor-agent each iteration until .ralph/DONE exists.
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
WORKSPACE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
RALPH_DIR="$SCRIPT_DIR/.ralph"
PROMPT_FILE="$SCRIPT_DIR/PROMPT.md"
MAX_ITERS="${1:-15}"
MODEL="${RALPH_MODEL:-auto}"
SLEEP_SECS="${RALPH_SLEEP:-2}"

mkdir -p "$RALPH_DIR"

if ! command -v cursor-agent >/dev/null 2>&1; then
  echo "错误: 未找到 cursor-agent。请先安装 Cursor CLI。"
  echo "  https://docs.cursor.com/cli"
  exit 1
fi

if [[ ! -f "$PROMPT_FILE" ]]; then
  echo "错误: 找不到 PROMPT 文件: $PROMPT_FILE"
  exit 1
fi

echo "========================================"
echo " Ralph Android 环境搭建循环"
echo "========================================"
echo "工作区:     $WORKSPACE_ROOT"
echo "最大轮数:   $MAX_ITERS"
echo "模型:       $MODEL"
echo "进度文件:   $RALPH_DIR/progress.md"
echo "收敛标志:   $RALPH_DIR/DONE"
echo "========================================"

for ((i = 1; i <= MAX_ITERS; i++)); do
  echo ""
  echo "===== Ralph 第 $i / $MAX_ITERS 轮 ====="

  if [[ -f "$RALPH_DIR/DONE" ]]; then
    echo "环境已就绪 ✅ 退出"
    exit 0
  fi

  echo "正在调用 cursor-agent ..."
  cat "$PROMPT_FILE" | cursor-agent -p --force --trust \
    --model "$MODEL" \
    --output-format text \
    --workspace "$WORKSPACE_ROOT" \
    || echo "警告: 第 $i 轮 cursor-agent 返回非零退出码，继续下一轮 ..."

  if [[ -f "$RALPH_DIR/DONE" ]]; then
    echo "环境已就绪 ✅ 退出"
    exit 0
  fi

  echo "等待 ${SLEEP_SECS}s 后进入下一轮 ..."
  sleep "$SLEEP_SECS"
done

echo ""
echo "已达最大轮数 ($MAX_ITERS) 仍未收敛。"
echo "请查看进度: $RALPH_DIR/progress.md"
exit 1
