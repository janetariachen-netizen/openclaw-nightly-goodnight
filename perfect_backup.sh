# 完美备份方案 (Perfect Backup)

> **Billions Bots 完整备份策略与自动化方案**
> 版本: 1.0
> 更新日期: 2026-02-22
> 责任人: 陈醋 (主) + 路飞 (VPS部分)

---

## 🎯 备份原则 (来自RISKCONTROL.md)

### 核心准则
**"每日三备，保留两份，循环覆盖"**

| 指标 | 标准 |
|------|------|
| **备份频率** | 每日3次 (08:00 / 16:00 / 24:00) |
| **保留版本** | 最近2个版本 |
| **覆盖策略** | 第3个及更早自动删除 |
| **存储位置** | 本地 + VPS 双备份 |
| **验证机制** | 每次备份后校验文件完整性 |

---

## 📦 备份范围清单

### 1. 核心配置文件 (Critical)
| 文件 | 位置 | 说明 | 优先级 |
|------|------|------|--------|
| `openclaw.json` | `~/.openclaw/` | 主配置 | 🔴 最高 |
| `openclaw.json` | `~/.openclaw-second/` | 陈醋配置 | 🔴 最高 |
| `sessions.json` | `.../sessions/` | 会话状态 | 🟡 高 |

### 2. Markdown文档 (Important)
| 类别 | 文件示例 | 说明 |
|------|----------|------|
| 基本法 | `BILLIONS_BOTS.md` | 最高治理文件 |
| 风控 | `RISKCONTROL.md` | 安全红线 |
| 角色 | `AGENTS.md` | Bot角色定义 |
| 任务 | `DAILY_TASKS.md` | 每日任务 |
| 监控 | `HEARTBEAT.md` | 健康检查 |
| 救援 | `EMERGENCY_RESCUE.md` | 紧急流程 |
| 项目 | `PROJECTS.md` | 项目追踪 |
| 看板 | `BOT_DASHBOARD.md` | 状态监控 |

### 3. API凭证 (Sensitive)
| 类型 | 位置 | 说明 |
|------|------|------|
| Telegram Token | 环境变量/配置 | Bot连接凭证 |
| API Keys | `openclaw.json` | LLM API密钥 |
| SSH密钥 | `~/.ssh/` | 服务器访问 |

### 4. Memory数据 (Optional)
| 文件 | 位置 | 说明 |
|------|------|------|
| `main.sqlite` | `~/.openclaw/memory/` | 语义记忆 |

---

## 🔄 自动化备份脚本

### 主备份脚本 (Mac/VPS通用)

**保存为: `~/.openclaw-second/.pi/perfect_backup.sh`**

```bash
#!/bin/bash
# Billions Bots 完美备份脚本
# 使用: bash perfect_backup.sh [instance_name]

set -euo pipefail

# 配置
INSTANCE_NAME="${1:-main}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
DATE=$(date +%Y-%m-%d)

# 根据实例确定路径
if [ "$INSTANCE_NAME" == "chencu" ]; then
    OPENCLAW_HOME="${OPENCLAW_HOME:-$HOME/.openclaw-second}"
    BOT_NAME="陈醋"
    PORT="18790"
elif [ "$INSTANCE_NAME" == "luffy" ]; then
    OPENCLAW_HOME="${OPENCLAW_HOME:-$HOME/.openclaw-luffy}"
    BOT_NAME="路飞"
    PORT="18791"
else
    OPENCLAW_HOME="${OPENCLAW_HOME:-$HOME/.openclaw}"
    BOT_NAME="陈皮"
    PORT="18789"
fi

BACKUP_DIR="$OPENCLAW_HOME/backups/$DATE"
LOG_FILE="$OPENCLAW_HOME/backups/backup.log"

# 颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 日志函数
log() {
    echo -e "${GREEN}[$(date '+%H:%M:%S')]${NC} $1" | tee -a "$LOG_FILE"
}

error() {
    echo -e "${RED}[$(date '+%H:%M:%S')] ERROR:${NC} $1" | tee -a "$LOG_FILE"
}

warn() {
    echo -e "${YELLOW}[$(date '+%H:%M:%S')] WARN:${NC} $1" | tee -a "$LOG_FILE"
}

# 开始备份
log "🚀 开始备份 $BOT_NAME ($INSTANCE_NAME) - $TIMESTAMP"

# 创建备份目录
mkdir -p "$BACKUP_DIR"/{config,workspace,memory,ssh}

# 1. 备份核心配置
log "📋 备份核心配置..."
if [ -f "$OPENCLAW_HOME/openclaw.json" ]; then
    cp "$OPENCLAW_HOME/openclaw.json" "$BACKUP_DIR/config/openclaw.json.$TIMESTAMP.bak"
    log "  ✓ openclaw.json"
else
    warn "  ⚠ openclaw.json 不存在"
fi

# 2. 备份Markdown文档
log "📝 备份Markdown文档..."
WORKSPACE_DIR="$OPENCLAW_HOME/workspace"
if [ -d "$WORKSPACE_DIR" ]; then
    cp "$WORKSPACE_DIR"/*.md "$BACKUP_DIR/workspace/" 2>/dev/null || true
    log "  ✓ Markdown文档 ($(ls "$WORKSPACE_DIR"/*.md 2>/dev/null | wc -l) 个)"
else
    warn "  ⚠ workspace目录不存在"
fi

# 3. 备份Memory (如果存在)
if [ -d "$OPENCLAW_HOME/memory" ]; then
    log "🧠 备份Memory..."
    cp "$OPENCLAW_HOME/memory/"*.sqlite "$BACKUP_DIR/memory/" 2>/dev/null || true
    log "  ✓ Memory数据库"
fi

# 4. 备份SSH密钥 (仅备份密钥名，不备份私钥内容到日志)
if [ -d "$HOME/.ssh" ]; then
    log "🔑 备份SSH配置清单..."
    ls -la "$HOME/.ssh/"*.pub 2>/dev/null | awk '{print $9}' > "$BACKUP_DIR/ssh/key_list.txt" || true
    log "  ✓ SSH公钥列表"
fi

# 5. 备份Bot状态
log "📊 备份Bot状态..."
openclaw status > "$BACKUP_DIR/bot_status_$TIMESTAMP.txt" 2>&1 || warn "  ⚠ 无法获取状态"

# 6. 生成备份清单
cat > "$BACKUP_DIR/BACKUP_MANIFEST_$TIMESTAMP.txt" << EOF
Billions Bots Backup Manifest
=============================
Bot: $BOT_NAME ($INSTANCE_NAME)
时间: $(date '+%Y-%m-%d %H:%M:%S %Z')
主机: $(hostname)
用户: $(whoami)

备份内容:
EOF

ls -laR "$BACKUP_DIR" >> "$BACKUP_DIR/BACKUP_MANIFEST_$TIMESTAMP.txt"

# 7. 压缩备份
log "🗜️  压缩备份..."
cd "$OPENCLAW_HOME/backups"
tar -czf "${INSTANCE_NAME}_${TIMESTAMP}.tar.gz" "$DATE"
rm -rf "$DATE"
log "  ✓ 备份包: ${INSTANCE_NAME}_${TIMESTAMP}.tar.gz"

# 8. 清理旧备份（只保留最近2个）
log "🧹 清理旧备份..."
BACKUP_COUNT=$(ls -1t "${INSTANCE_NAME}"_*.tar.gz 2>/dev/null | wc -l)
if [ "$BACKUP_COUNT" -gt 2 ]; then
    ls -1t "${INSTANCE_NAME}"_*.tar.gz | tail -n +3 | xargs -I {} rm -f {}
    log "  ✓ 已清理旧备份，保留最近2个"
else
    log "  ℹ 备份数量 ($BACKUP_COUNT) 未超限"
fi

# 9. 验证备份
log "✅ 验证备份..."
LATEST_BACKUP=$(ls -1t "${INSTANCE_NAME}"_*.tar.gz | head -1)
if [ -f "$LATEST_BACKUP" ] && [ -s "$LATEST_BACKUP" ]; then
    FILE_SIZE=$(du -h "$LATEST_BACKUP" | cut -f1)
    log "  ✓ 备份验证通过 ($FILE_SIZE)"
    log "📦 最新备份: $LATEST_BACKUP"
else
    error "  ✗ 备份验证失败"
    exit 1
fi

log "🎉 备份完成！"
echo ""
echo "备份位置: $OPENCLAW_HOME/backups/"
echo "备份文件: $LATEST_BACKUP"
echo "备份大小: $FILE_SIZE"
