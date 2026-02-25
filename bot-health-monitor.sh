#!/bin/bash
# 四Bot健康监控与自动修复脚本
# 由肉桂每5分钟执行一次

LOG_FILE="/root/.openclaw/workspace/bot-monitor.log"
ALERT_LOG="/root/.openclaw/workspace/bot-alerts.log"

# 日志函数
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a $LOG_FILE
}

alert() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] 🚨 $1" | tee -a $ALERT_LOG
    # 发送Telegram告警
    if [ -n "${TELEGRAM_BOT_TOKEN:-}" ] && [ -n "${TELEGRAM_CHAT_ID:-}" ]; then
        curl -s -X POST "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
            -d "chat_id=${TELEGRAM_CHAT_ID}" \
            -d "text=$1" > /dev/null 2>&1 || true
    fi
}

# 检查VPS Bot
check_vps_bots() {
    log "=== 检查VPS Bots ==="
    
    # 检查肉桂
    if ! pgrep -f "openclaw.*18789" > /dev/null; then
        log "❌ 肉桂离线，尝试重启..."
        systemctl restart openclaw-gateway.service 2>/dev/null || \
            OPENCLAW_HOME=/root/.openclaw nohup openclaw gateway start --port 18789 > /tmp/rougui-auto.log 2>&1 &
        sleep 3
        pgrep -f "openclaw.*18789" > /dev/null && log "✅ 肉桂已恢复" || alert "🚨 肉桂重启失败！"
    else
        log "✅ 肉桂正常"
    fi
    
    # 检查路飞
    if ! pgrep -f "openclaw.*18790" > /dev/null; then
        log "❌ 路飞离线，尝试重启..."
        systemctl restart openclaw-luffy.service 2>/dev/null || \
            OPENCLAW_HOME=/root/.openclaw-luffy nohup openclaw gateway start --port 18790 > /tmp/luffy-auto.log 2>&1 &
        sleep 3
        pgrep -f "openclaw.*18790" > /dev/null && log "✅ 路飞已恢复" || alert "🚨 路飞重启失败！"
    else
        log "✅ 路飞正常"
    fi
}

# 检查Mac Bot（通过Tailscale）
check_mac_bots() {
    log "=== 检查Mac Bots ==="
    
    # 检查Tailscale连接
    if ! ping -c 1 -W 3 100.69.50.53 > /dev/null 2>&1; then
        log "❌ Mac Tailscale离线"
        alert "⚠️ Mac离线，无法检查陈皮陈醋"
        return
    fi
    
    # 检查陈皮
    CHENPI_OK=$(ssh -i /root/.ssh/mac_awaken -o ConnectTimeout=5 -o StrictHostKeyChecking=no \
        apple@100.69.50.53 "pgrep -f 'openclaw.*18789' > /dev/null && echo 'OK' || echo 'FAIL'" 2>/dev/null)
    
    if [ "$CHENPI_OK" != "OK" ]; then
        log "❌ 陈皮离线，尝试重启..."
        ssh -i /root/.ssh/mac_awaken -o ConnectTimeout=10 -o StrictHostKeyChecking=no \
            apple@100.69.50.53 "launchctl load ~/Library/LaunchAgents/ai.openclaw.gateway.plist 2>/dev/null" 2>/dev/null
        sleep 3
        alert "🚨 陈皮已尝试重启，请检查"
    else
        log "✅ 陈皮正常"
    fi
    
    # 检查陈醋
    CHENCU_OK=$(ssh -i /root/.ssh/mac_awaken -o ConnectTimeout=5 -o StrictHostKeyChecking=no \
        apple@100.69.50.53 "pgrep -f 'openclaw.*18790' > /dev/null && echo 'OK' || echo 'FAIL'" 2>/dev/null)
    
    if [ "$CHENCU_OK" != "OK" ]; then
        log "❌ 陈醋离线，尝试重启..."
        ssh -i /root/.ssh/mac_awaken -o ConnectTimeout=10 -o StrictHostKeyChecking=no \
            apple@100.69.50.53 "launchctl load ~/Library/LaunchAgents/ai.openclaw.gateway-second.plist 2>/dev/null" 2>/dev/null
        sleep 3
        alert "🚨 陈醋已尝试重启，请检查"
    else
        log "✅ 陈醋正常"
    fi
}

# 消息响应检查（检测死锁）
check_message_response() {
    log "=== 检查消息响应 ==="
    
    # 检查delivery队列堆积
    if [ -d "/root/.openclaw/.openclaw/delivery-queue" ]; then
        QUEUE_COUNT=$(ls /root/.openclaw/.openclaw/delivery-queue/ 2>/dev/null | wc -l)
        if [ "$QUEUE_COUNT" -gt 10 ]; then
            alert "⚠️ 肉桂消息队列堆积: $QUEUE_COUNT 条"
        fi
    fi
    
    # 检查日志中的错误
    if tail -100 /root/.openclaw/workspace/bot-monitor.log 2>/dev/null | grep -q "failed\|error\|timeout"; then
        log "⚠️ 检测到近期错误，已记录"
    fi
}

# 主函数
main() {
    log "========== Bot健康检查开始 =========="
    check_vps_bots
    check_mac_bots
    check_message_response
    log "========== 检查完成 =========="
    echo "" >> $LOG_FILE
}

# 执行
main
