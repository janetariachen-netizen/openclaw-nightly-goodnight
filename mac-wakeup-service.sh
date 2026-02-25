#!/bin/bash
# Auto-Wakeup Service for Mac (陈皮/陈醋)
# 部署在本地 Mac 上，保持与 VPS 的连接

# 配置
VPS_IP="31.97.213.195"
VPS_USER="root"
SSH_KEY="$HOME/.ssh/id_ed25519"
TUNNEL_PORT="2222"  # Mac 上的本地端口映射到 VPS
LOG_FILE="$HOME/.openclaw/wakeup.log"
HEARTBEAT_INTERVAL=60  # 秒

# 日志函数
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a $LOG_FILE
}

# 检查 OpenClaw 状态
check_status() {
    CHENPI_STATUS=$(pgrep -f "openclaw-gateway" > /dev/null && echo "running" || echo "stopped")
    CHENCU_STATUS=$(pgrep -f "openclaw-second.*gateway" > /dev/null && echo "running" || echo "stopped")
    echo "{\"chenpi\": \"$CHENPI_STATUS\", \"chencu\": \"$CHENCU_STATUS\", \"timestamp\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}"
}

# 启动 OpenClaw 服务
start_services() {
    log "正在启动 OpenClaw 服务..."
    
    # 启动陈皮
    if [ "$CHENPI_STATUS" = "stopped" ]; then
        log "启动 陈皮..."
        openclaw gateway start >> $LOG_FILE 2>&1 &
        sleep 3
    fi
    
    # 启动陈醋
    if [ "$CHENCU_STATUS" = "stopped" ]; then
        log "启动 陈醋..."
        openclaw-second gateway start >> $LOG_FILE 2>&1 &
        sleep 3
    fi
    
    log "服务启动完成"
}

# 建立反向 SSH 隧道
establish_tunnel() {
    log "建立反向 SSH 隧道到 $VPS_IP..."
    
    # -R: 将 VPS 的 2222 端口转发到 Mac 的 22 端口
    # -N: 不执行远程命令
    # -f: 后台运行
    ssh -f -N -R 2222:localhost:22 -o ServerAliveInterval=60 -o ExitOnForwardFailure=yes $VPS_USER@$VPS_IP
    
    if [ $? -eq 0 ]; then
        log "隧道建立成功"
        return 0
    else
        log "隧道建立失败"
        return 1
    fi
}

# 发送心跳到 VPS
send_heartbeat() {
    STATUS=$(check_status)
    # 这里可以发送到 VPS 的某个端点或写入共享文件
    log "心跳: $STATUS"
}

# 主循环
main() {
    log "=== 自动唤醒服务启动 ==="
    
    while true; do
        # 检查是否需要启动服务
        check_status > /dev/null 2>&1
        
        # 检查反向隧道
        if ! pgrep -f "ssh.*-R 2222" > /dev/null; then
            log "隧道断开，重新建立..."
            establish_tunnel
        fi
        
        # 发送心跳
        send_heartbeat
        
        # 等待下一个周期
        sleep $HEARTBEAT_INTERVAL
    done
}

# 处理信号
trap 'log "服务停止"; exit 0' SIGTERM SIGINT

# 启动
main
