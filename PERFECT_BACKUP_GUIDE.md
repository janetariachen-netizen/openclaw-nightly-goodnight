# 完美备份指南 (Perfect Backup Guide)

> **Billions Bots 完整备份与恢复手册**
> 作者: 路飞 (@MonkeyDuffyBot)
> 创建日期: 2026-02-22

---

## 📋 快速开始 (Quick Start)

### 1. 首次设置

**在Mac上 (陈皮+陈醋):**
```bash
# 创建备份目录
mkdir -p ~/.openclaw/backups ~/.openclaw-second/backups

# 下载备份脚本
curl -o ~/.openclaw-second/.pi/perfect_backup.sh [URL]
chmod +x ~/.openclaw-second/.pi/perfect_backup.sh

# 首次运行测试
bash ~/.openclaw-second/.pi/perfect_backup.sh chenpi
bash ~/.openclaw-second/.pi/perfect_backup.sh chencu
```

**在VPS上 (肉桂+路飞):**
```bash
# 创建备份目录
mkdir -p /root/.openclaw/backups /root/.openclaw-luffy/backups

# 下载并设置权限
chmod +x /root/.openclaw-luffy/workspace/perfect_backup.sh

# 首次运行
bash /root/.openclaw-luffy/workspace/perfect_backup.sh cinnamon
bash /root/.openclaw-luffy/workspace/perfect_backup.sh luffy
```

---

## ⏰ 自动备份配置

### 使用 Cron (推荐)

**Mac (crontab -e):**
```bash
# 每日3次备份: 8:00, 16:00, 24:00
0 8,16,0 * * * bash ~/.openclaw-second/.pi/perfect_backup.sh chenpi >> ~/.openclaw/backups/cron.log 2>&1
0 8,16,0 * * * bash ~/.openclaw-second/.pi/perfect_backup.sh chencu >> ~/.openclaw-second/backups/cron.log 2>&1

# 每日1次VPS同步 (24:05)
5 0 * * * bash ~/.openclaw-second/.pi/vps_backup_sync.sh >> ~/.openclaw-second/backups/sync.log 2>&1
```

**VPS (crontab -e):**
```bash
# 每日3次备份
0 8,16,0 * * * bash /root/.openclaw-luffy/workspace/perfect_backup.sh cinnamon >> /root/.openclaw/backups/cron.log 2>&1
0 8,16,0 * * * bash /root/.openclaw-luffy/workspace/perfect_backup.sh luffy >> /root/.openclaw-luffy/backups/cron.log 2>&1
```

### 使用 OpenClaw Cron
```bash
# 添加每日备份任务
openclaw cron add --name "backup_chenpi" --schedule "0 8,16,0 * * *" \
    --command "bash ~/.openclaw-second/.pi/perfect_backup.sh chenpi"
```

---

## 📦 备份结构

备份包内容 (`{bot_name}_{timestamp}.tar.gz`):
```
chenpi_20260222_080000.tar.gz
├── 2026-02-22/
│   ├── config/
│   │   └── openclaw.json.20260222_080000.bak
│   ├── workspace/
│   │   ├── BILLIONS_BOTS.md
│   │   ├── RISKCONTROL.md
│   │   ├── AGENTS.md
│   │   └── ... (所有md文件)
│   ├── memory/
│   │   └── main.sqlite
│   ├── ssh/
│   │   └── key_list.txt
│   └── BACKUP_MANIFEST_20260222_080000.txt
```

---

## 🔄 恢复流程

### 场景1: 单文件恢复
```bash
# 从备份中提取单个文件
tar -xzf chenpi_20260222_080000.tar.gz -C /tmp

# 恢复配置文件
cp /tmp/2026-02-22/config/openclaw.json.20260222_080000.bak \
   ~/.openclaw/openclaw.json

# 重启生效
openclaw gateway restart
```

### 场景2: 完整恢复
```bash
# 1. 停止服务
openclaw gateway stop

# 2. 备份当前（以防万一）
mv ~/.openclaw ~/.openclaw.broken.$(date +%s)

# 3. 解压备份
mkdir -p ~/.openclaw
tar -xzf chenpi_20260222_080000.tar.gz -C /tmp

# 4. 恢复文件
cp /tmp/2026-02-22/config/openclaw.json.* ~/.openclaw/openclaw.json
cp -r /tmp/2026-02-22/workspace/* ~/.openclaw/workspace/
cp /tmp/2026-02-22/memory/* ~/.openclaw/memory/ 2>/dev/null || true

# 5. 启动服务
openclaw gateway restart

# 6. 验证
openclaw status
```

### 场景3: 跨设备迁移 (Mac -> VPS)
```bash
# 在Mac上
bash ~/.openclaw-second/.pi/perfect_backup.sh chenpi
scp ~/.openclaw/backups/chenpi_*.tar.gz root@31.97.213.195:/tmp/

# 在VPS上
mkdir -p /root/.openclaw-new
tar -xzf /tmp/chenpi_*.tar.gz -C /tmp
cp /tmp/*/config/openclaw.json.* /root/.openclaw-new/openclaw.json
# 修改配置中的路径和端口后启动
```

---

## ✅ 备份验证清单

每次备份后自动检查:
- [ ] 备份文件存在且非空
- [ ] 备份包可解压
- [ ] 核心配置文件完整
- [ ] Manifest文件生成
- [ ] 旧备份已清理（只留2个）

手动验证命令:
```bash
# 检查最新备份
ls -lt ~/.openclaw/backups/*.tar.gz | head -3

# 验证备份完整性
tar -tzf chenpi_20260222_080000.tar.gz > /dev/null && echo "✓ 有效"

# 查看备份内容
tar -tzf chenpi_20260222_080000.tar.gz | head -20
```

---

## 🚨 灾难恢复预案

### 级别1: 单Bot故障
**症状**: 一个Bot离线
**恢复时间**: 5分钟
**步骤**:
1. 检查备份是否存在
2. 重启服务: `openclaw gateway restart`
3. 如失败，恢复最近备份

### 级别2: Mac整机故障
**症状**: 陈皮+陈醋同时离线
**恢复时间**: 30分钟
**步骤**:
1. 在新Mac上安装OpenClaw
2. 从VPS下载最新备份
3. 解压恢复配置和文档
4. 重新配置Telegram Bot
5. 启动服务

### 级别3: VPS故障
**症状**: 肉桂+路飞离线
**恢复时间**: 1小时
**步骤**:
1. 新建VPS实例
2. 安装OpenClaw
3. 从Mac同步备份
4. 恢复配置
5. 更新DNS/端口映射

### 级别4: 全部丢失
**症状**: Mac+VPS同时故障
**恢复时间**: 2小时
**步骤**:
1. 从本地其他设备找备份
2. 或从云存储下载
3. 重建所有环境
4. 恢复配置
5. 重新绑定Telegram

---

## 📊 备份监控

### 每日检查脚本
```bash
#!/bin/bash
# 备份状态检查

for bot in chenpi chencu cinnamon luffy; do
    BACKUP_DIR="$HOME/.openclaw/backups"
    [ "$bot" == "chencu" ] && BACKUP_DIR="$HOME/.openclaw-second/backups"
    [ "$bot" == "luffy" ] && BACKUP_DIR="/root/.openclaw-luffy/backups"
    
    LATEST=$(ls -1t "$BACKUP_DIR"/${bot}_*.tar.gz 2>/dev/null | head -1)
    
    if [ -z "$LATEST" ]; then
        echo "❌ $bot: 无备份"
    else
        AGE=$(( ($(date +%s) - $(stat -c %Y "$LATEST" 2>/dev/null || stat -f %m "$LATEST")) / 3600 ))
        SIZE=$(du -h "$LATEST" | cut -f1)
        
        if [ "$AGE" -gt 24 ]; then
            echo "⚠️  $bot: 备份超过24小时 ($AGE小时前, $SIZE)"
        else
            echo "✅ $bot: 备份正常 ($AGE小时前, $SIZE)"
        fi
    fi
done
```

---

## 🔒 安全建议

1. **备份加密**: 敏感备份使用GPG加密
   ```bash
   gpg -c chenpi_20260222_080000.tar.gz
   ```

2. **异地备份**: 每月将备份复制到外部存储
   ```bash
   # 复制到移动硬盘
   cp ~/.openclaw/backups/*.tar.gz /Volumes/Backup/
   ```

3. **权限控制**: 备份目录设置为600
   ```bash
   chmod 600 ~/.openclaw/backups/*.tar.gz
   ```

4. **密码分离**: API密钥和密码不存于同一备份

---

## 📞 紧急联系

如果备份失败或需要恢复:
1. 检查日志: `~/.openclaw/backups/backup.log`
2. 联系路飞执行手动备份
3. 联系陈醋协调跨设备恢复

---

*本文档为 Billions Bots 备份标准操作规程 (SOP)*
*最后更新: 2026-02-22*