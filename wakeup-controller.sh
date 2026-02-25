#!/bin/bash
# 唤醒脚本 - 运行在 VPS (肉桂) 上
# 用于唤醒本地的陈皮和陈醋

# 配置
MAC_LOCAL_PORT="2222"  # 反向 SSH 隧道端口
MAC_USER="chenbai"     # Mac 上的用户名，需要确认
SSH_KEY="/root/.ssh/id_ed25519_mac"  # 用于连接 Mac 的密钥
LOG_FILE="/root/.openclaw/workspace/wakeup.log"

# 日志函数
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a $LOG_FILE
}

# 显示帮助
show_help() {
    cat << EOF
使用方法:
  $0 [命令]

命令:
  status      - 检查陈皮和陈醋状态
  wake        - 唤醒陈皮和陈醋
  restart     - 重启陈皮和陈醋
  tunnel      - 检查反向 SSH 隧道状态
  install     - 安装唤醒服务到 Mac

示例:
  $0 status    # 查看状态
  $0 wake      # 唤醒服务
EOF
}

# 检查反向隧道状态
check_tunnel() {
    if ss -tlnp | grep -q ":$MAC_LOCAL_PORT"; then
        log "✅ 反向 SSH 隧道正常 (端口 $MAC_LOCAL_PORT)"
        return 0
    else
        log "❌ 反向 SSH 隧道未建立"
        return 1
    fi
}

# 通过反向隧道执行命令
run_on_mac() {
    local cmd="$1"
    if check_tunnel; then
        ssh -p $MAC_LOCAL_PORT -o ConnectTimeout=5 -o StrictHostKeyChecking=no $MAC_USER@localhost "$cmd" 2>&1
        return $?
    else
        log "❌ 无法连接到 Mac，隧道未建立"
        return 1
    fi
}

# 检查状态
check_status() {
    log "=== 检查本地 Bot 状态 ==="
    
    if ! check_tunnel; then
        echo "⚠️  无法连接到 Mac，可能是："
        echo "   1. Mac 处于睡眠状态"
        echo "   2. 反向 SSH 隧道未建立"
        echo "   3. Mac 上的唤醒服务未运行"
        return 1
    fi
    
    log "陈皮状态:"
    run_on_mac "pgrep -f 'openclaw-gateway' > /dev/null && echo '✅ 运行中' || echo '❌ 未运行'"
    
    log "陈醋状态:"
    run_on_mac "pgrep -f 'openclaw-second.*gateway' > /dev/null && echo '✅ 运行中' || echo '❌ 未运行'"
}

# 唤醒 Mac 上的服务
wake_services() {
    log "=== 唤醒陈皮和陈醋 ==="
    
    if ! check_tunnel; then
        log "❌ 无法唤醒：隧道未建立"
        log "💡 提示：Mac 需要运行 'wakeup-service.sh' 并建立反向 SSH 隧道"
        return 1
    fi
    
    log "执行唤醒脚本..."
    run_on_mac "~/.openclaw/wakeup.sh"
    
    sleep 3
    check_status
}

# 重启服务
restart_services() {
    log "=== 重启陈皮和陈醋 ==="
    
    if ! check_tunnel; then
        log "❌ 无法重启：隧道未建立"
        return 1
    fi
    
    log "停止现有服务..."
    run_on_mac "pkill -f 'openclaw-gateway' 2>/dev/null; pkill -f 'openclaw-second.*gateway' 2>/dev/null; sleep 2"
    
    log "启动服务..."
    run_on_mac "~/.openclaw/wakeup.sh"
    
    sleep 3
    check_status
}

# 安装指导
show_install_guide() {
    cat << 'EOF'

========================================
   自动唤醒服务安装指南
========================================

需要在 Mac (陈皮/陈醋) 上执行以下步骤：

1. 复制服务脚本到 Mac:
   scp mac-wakeup-service.sh chenbai@<mac-ip>:~/.openclaw/

2. 在 Mac 上创建启动脚本:
   chmod +x ~/.openclaw/mac-wakeup-service.sh

3. 设置开机自动启动（可选）:
   # 创建 LaunchAgent plist 文件
   # 或使用 crontab: @reboot /Users/chenbai/.openclaw/mac-wakeup-service.sh

4. 手动启动服务:
   nohup ~/.openclaw/mac-wakeup-service.sh > /dev/null 2>&1 &

5. 在 VPS 上配置 SSH 密钥:
   ssh-keygen -t ed25519 -f /root/.ssh/id_ed25519_mac
   ssh-copy-id -i /root/.ssh/id_ed25519_mac.pub chenbai@<mac-ip>

6. 从 Mac 建立反向 SSH 隧道:
   ssh -f -N -R 2222:localhost:22 root@31.97.213.195

========================================
EOF
}

# 主函数
main() {
    case "$1" in
        status)
            check_status
            ;;
        wake)
            wake_services
            ;;
        restart)
            restart_services
            ;;
        tunnel)
            check_tunnel
            ;;
        install)
            show_install_guide
            ;;
        *)
            show_help
            ;;
    esac
}

# 运行
main "$@"
