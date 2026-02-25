#!/bin/bash
# OpenClaw一键更新命令
# 复制这整行在Mac终端执行:

bash -c '
set -e
echo "🚀 OpenClaw一键更新开始..."

# 备份
mkdir -p ~/backup_$(date +%Y%m%d_%H%M%S) && cp -r ~/.openclaw ~/.openclaw-second ~/backup_$(date +%Y%m%d_%H%M%S)/ 2>/dev/null || true
echo "✅ 备份完成"

# 停止
export OPENCLAW_HOME="$HOME/.openclaw" && openclaw gateway stop 2>/dev/null || true
export OPENCLAW_HOME="$HOME/.openclaw-second" && openclaw gateway stop 2>/dev/null || true
echo "✅ 服务已停止"

# 更新
npm update -g openclaw
echo "✅ OpenClaw已更新到: $(openclaw --version | head -1)"

# 启动
export OPENCLAW_HOME="$HOME/.openclaw" && nohup openclaw gateway > /dev/null 2>&1 &
sleep 3
export OPENCLAW_HOME="$HOME/.openclaw-second" && nohup openclaw gateway > /dev/null 2>&1 &
sleep 3
echo "✅ 服务已启动"

# 验证
lsof -nP -iTCP:18789,18790 -sTCP:LISTEN | grep node && echo "✅ 陈皮和陈醋运行正常!"
echo "🎉 更新完成!"
'
