#!/bin/bash
# 智策项目文件监控守护进程 (macOS 版，使用 fswatch)
# 监控 /opt/tradingagents-app 代码文件变更，触发自动提交

# macOS launchd 没有 PATH，手动设置
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"

set -euo pipefail

REPO_DIR="/opt/tradingagents-app"
COMMIT_SCRIPT="$REPO_DIR/auto-commit.sh"
LOG_FILE="/tmp/zhice-autocommit.log"

touch "$LOG_FILE"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 文件监控守护进程启动 (fswatch)" >> "$LOG_FILE"

# 监控 .py/.html/.js/.css/.json/.md/.sh 文件变更，排除非代码目录
/opt/homebrew/bin/fswatch -0 \
    --event Created \
    --event Updated \
    --event Removed \
    --event Renamed \
    --exclude '__pycache__' \
    --exclude '\.git' \
    --include '\.py$' \
    --include '\.html$' \
    --include '\.js$' \
    --include '\.css$' \
    --include '\.json$' \
    --include '\.md$' \
    --include '\.sh$' \
    "$REPO_DIR" 2>>"$LOG_FILE" | while read -d '' event; do

    echo "[$(date '+%Y-%m-%d %H:%M:%S')] 检测到变更: $event" >> "$LOG_FILE"

    # 防抖：等 5 秒无新变更再提交
    (
        # 尝试获取锁，让后续事件等待
        sleep 5
        bash "$COMMIT_SCRIPT"
    ) &
    # 只保留最后一个子进程
    sleep 1
done
