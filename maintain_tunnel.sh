#!/bin/bash
# Mac自动反向隧道维护脚本
# 添加到Mac的cron: */5 * * * * /Users/apple/.openclaw-second/.pi/maintain_tunnel.sh
# 或者使用launchd

VPS_IP="31.97.213.195"
VPS_USER="root"
VPS_PORT="2222"
LOCAL_PORT="22"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] 检查反向隧道..."

# 检查隧道是否已存在
if nc -z localhost $VPS_PORT 2>/dev/null; then
    echo "✓ 隧道已存在，无需操作"
    exit 0
fi

# 检查是否有旧的ssh进程
PIDS=$(ps aux | grep "ssh.*-R.*$VPS_PORT" | grep -v grep | awk '{print $2}')
if [ -n "$PIDS" ]; then
    echo "清理旧进程: $PIDS"
    echo "$PIDS" | xargs kill -9 2>/dev/null
fi

# 建立新的反向隧道
echo "建立新的反向隧道..."
nohup ssh -o StrictHostKeyChecking=no -o ServerAliveInterval=60 -o ServerAliveCountMax=3 \
    -o ExitOnForwardFailure=yes -R ${VPS_PORT}:localhost:${LOCAL_PORT} ${VPS_USER}@${VPS_IP} \
    "echo '隧道建立成功: $(date)' >> /root/tunnel.log; sleep infinity" > /dev/null 2>&1 &
echo $! > /tmp/tunnel.pid

echo "✓ 隧道已建立，PID: $!"
