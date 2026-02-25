#!/bin/bash
# 更新所有OpenClaw到最新版本
# 适用于陈皮和陈醋 (Mac)

set -e

echo "🚀 OpenClaw 全量更新脚本"
echo "=========================="

# 检查当前版本
echo ""
echo "📋 当前版本检查:"
echo "---"

# 陈皮
echo "🟡 陈皮 (chenpi):"
export OPENCLAW_HOME="$HOME/.openclaw"
CURRENT_CHENPI=$(openclaw status 2>/dev/null | grep -oE '[0-9]{4}\.[0-9]\.[0-9]+-[0-9]+' | head -1 || echo "未知")
echo "   当前版本: $CURRENT_CHENPI"

# 陈醋
echo "🔵 陈醋 (chencu):"
export OPENCLAW_HOME="$HOME/.openclaw-second"
CURRENT_CHENCU=$(openclaw status 2>/dev/null | grep -oE '[0-9]{4}\.[0-9]\.[0-9]+-[0-9]+' | head -1 || echo "未知")
echo "   当前版本: $CURRENT_CHENCU"

# 查看最新版本
echo ""
echo "🌐 检查npm最新版本..."
LATEST=$(npm view openclaw version 2>/dev/null || echo "查询失败")
echo "   最新版本: $LATEST"

if [ "$CURRENT_CHENPI" = "$LATEST" ] && [ "$CURRENT_CHENCU" = "$LATEST" ]; then
    echo ""
    echo "✅ 所有OpenClaw已经是最新版本！"
    exit 0
fi

echo ""
echo "⚠️  发现新版本，准备更新..."
echo ""

# 更新步骤
read -p "确认更新? (y/n): " confirm
if [ "$confirm" != "y" ]; then
    echo "❌ 已取消"
    exit 1
fi

# 1. 先备份
echo ""
echo "💾 步骤1: 备份当前配置..."
BACKUP_TIME=$(date +%Y%m%d_%H%M%S)
mkdir -p ~/openclaw_backup_$BACKUP_TIME

cp -r ~/.openclaw ~/openclaw_backup_$BACKUP_TIME/chenpi 2>/dev/null || true
cp -r ~/.openclaw-second ~/openclaw_backup_$BACKUP_TIME/chencu 2>/dev/null || true
echo "   ✓ 备份完成: ~/openclaw_backup_$BACKUP_TIME"

# 2. 停止服务
echo ""
echo "🛑 步骤2: 停止当前服务..."
export OPENCLAW_HOME="$HOME/.openclaw"
openclaw gateway stop 2>/dev/null || echo "   陈皮已停止或未运行"

export OPENCLAW_HOME="$HOME/.openclaw-second"
openclaw gateway stop 2>/dev/null || echo "   陈醋已停止或未运行"

sleep 2

# 3. 更新OpenClaw
echo ""
echo "📦 步骤3: 更新OpenClaw..."
npm update -g openclaw

# 4. 验证更新
echo ""
echo "✅ 步骤4: 验证更新..."
NEW_VERSION=$(openclaw --version 2>&1 | head -1)
echo "   新版本: $NEW_VERSION"

# 5. 重启服务
echo ""
echo "🔄 步骤5: 重启服务..."

echo "   启动陈皮..."
export OPENCLAW_HOME="$HOME/.openclaw"
nohup openclaw gateway > /dev/null 2>&1 &
sleep 3

echo "   启动陈醋..."
export OPENCLAW_HOME="$HOME/.openclaw-second"
nohup openclaw gateway > /dev/null 2>&1 &
sleep 3

# 6. 最终检查
echo ""
echo "📊 步骤6: 最终检查..."
sleep 2

export OPENCLAW_HOME="$HOME/.openclaw"
CHENPI_STATUS=$(openclaw gateway status 2>/dev/null | grep -E "Gateway service|running" | head -1 || echo "未运行")
echo "   陈皮: $CHENPI_STATUS"

export OPENCLAW_HOME="$HOME/.openclaw-second"
CHENCU_STATUS=$(openclaw gateway status 2>/dev/null | grep -E "Gateway service|running" | head -1 || echo "未运行")
echo "   陈醋: $CHENCU_STATUS"

echo ""
echo "🎉 更新完成！"
echo "============="
echo "最新版本: $NEW_VERSION"
echo "备份位置: ~/openclaw_backup_$BACKUP_TIME"
echo ""
echo "如遇问题可恢复:"
echo "  rm -rf ~/.openclaw ~/.openclaw-second"
echo "  cp -r ~/openclaw_backup_$BACKUP_TIME/chenpi ~/.openclaw"
echo "  cp -r ~/openclaw_backup_$BACKUP_TIME/chencu ~/.openclaw-second"
