#!/bin/bash
# 从VPS同步文档到本地 (陈醋/陈皮使用)
# 运行: bash sync_from_vps.sh

set -e

VPS_IP="31.97.213.195"
VPS_USER="root"
VPS_PASS="0F?tvGvUV;WDWwXuN,by"

echo "🔄 从VPS同步最新文档..."

# 同步到陈醋工作区
echo "📥 同步到陈醋工作区..."
sshpass -p "$VPS_PASS" scp -o StrictHostKeyChecking=no "$VPS_USER@$VPS_IP:/root/.openclaw/workspace/PERFECT_BACKUP_GUIDE.md" "$HOME/.openclaw-second/workspace/" 2>/dev/null || echo "⚠️ PERFECT_BACKUP_GUIDE.md 同步失败"
sshpass -p "$VPS_PASS" scp -o StrictHostKeyChecking=no "$VPS_USER@$VPS_IP:/root/.openclaw/workspace/perfect_backup.sh" "$HOME/.openclaw-second/workspace/" 2>/dev/null || echo "⚠️ perfect_backup.sh 同步失败"
sshpass -p "$VPS_PASS" scp -o StrictHostKeyChecking=no "$VPS_USER@$VPS_IP:/root/.openclaw/workspace/EMERGENCY_RESCUE.md" "$HOME/.openclaw-second/workspace/" 2>/dev/null || echo "⚠️ EMERGENCY_RESCUE.md 同步失败"

# 同步到陈皮工作区
echo "📥 同步到陈皮工作区..."
sshpass -p "$VPS_PASS" scp -o StrictHostKeyChecking=no "$VPS_USER@$VPS_IP:/root/.openclaw/workspace/PERFECT_BACKUP_GUIDE.md" "$HOME/.openclaw/workspace/" 2>/dev/null || echo "⚠️ PERFECT_BACKUP_GUIDE.md 同步失败"
sshpass -p "$VPS_PASS" scp -o StrictHostKeyChecking=no "$VPS_USER@$VPS_IP:/root/.openclaw/workspace/perfect_backup.sh" "$HOME/.openclaw/workspace/" 2>/dev/null || echo "⚠️ perfect_backup.sh 同步失败"
sshpass -p "$VPS_PASS" scp -o StrictHostKeyChecking=no "$VPS_USER@$VPS_IP:/root/.openclaw/workspace/EMERGENCY_RESCUE.md" "$HOME/.openclaw/workspace/" 2>/dev/null || echo "⚠️ EMERGENCY_RESCUE.md 同步失败"

# 更新BOT_DASHBOARD.md
echo "📥 更新BOT_DASHBOARD..."
sshpass -p "$VPS_PASS" scp -o StrictHostKeyChecking=no "$VPS_USER@$VPS_IP:/root/.openclaw/workspace/BOT_DASHBOARD.md" "$HOME/.openclaw-second/workspace/" 2>/dev/null || echo "⚠️ BOT_DASHBOARD.md 同步失败"
sshpass -p "$VPS_PASS" scp -o StrictHostKeyChecking=no "$VPS_USER@$VPS_IP:/root/.openclaw/workspace/BOT_DASHBOARD.md" "$HOME/.openclaw/workspace/" 2>/dev/null || echo "⚠️ BOT_DASHBOARD.md 同步失败"

echo "✅ 同步完成！"
echo ""
echo "更新文件:"
ls -lh "$HOME/.openclaw-second/workspace/"*.md "$HOME/.openclaw-second/workspace/"*.sh 2>/dev/null | awk '{print $9}' | grep -E "(PERFECT|perfect|EMERGENCY)" || echo "无新文件"
