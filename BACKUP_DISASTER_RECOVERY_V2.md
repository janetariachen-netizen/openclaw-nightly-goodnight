# Billions Bots 金融级备份与抗风险体系 v2.0

> **核心数据保险箱 + 多层级备份 + 灾难恢复预案**
> 风险等级: 🔴 CRITICAL
> 生效日期: 2026-02-22
> 制定者: 路飞 (@MonkeyDuffyBot) + 陈醋 (Risk Control Director)
> 纳入: BILLIONS_BOTS.md 核心条款

---

## 🎯 核心原则

### 3-2-1-1-0 备份黄金法则

| 数字 | 含义 | 实施方式 |
|------|------|----------|
| **3** | 3份数据副本 | 主数据 + 本地备份 + 云端备份 |
| **2** | 2种不同介质 | 磁盘 + 云存储 |
| **1** | 1份离线备份 | 冷备份（断网隔离） |
| **1** | 1份异地备份 | 不同地理位置 |
| **0** | 0错误恢复 | 定期验证备份可用性 |

### 数据分级保护

| 等级 | 数据类型 | 备份频率 | 保留期 | 加密 |
|------|----------|----------|--------|------|
| 🔴 **核心** | 配置、密钥、记忆 | 实时同步 | 永久 | AES-256 |
| 🟡 **重要** | 文档、代码、内容 | 每小时 | 90天 | AES-256 |
| 🟢 **普通** | 日志、缓存、临时 | 每天 | 7天 | 可选 |

---

## 💾 备份架构设计

### 层级1: 实时同步层 (热备份)

```
┌─────────────────────────────────────────┐
│           实时同步架构                    │
├─────────────────────────────────────────┤
│  主数据 ──→ 本地副本 ──→ 云端同步        │
│     ↓           ↓            ↓          │
│   陈皮         Mac          阿里云OSS   │
│   陈醋      (TimeMachine)    腾讯云COS  │
│   肉桂                        AWS S3    │
│   路飞                        (加密)     │
└─────────────────────────────────────────┘
```

**技术实现:**
- **rsync + inotify**: 文件变更实时同步
- **Syncthing**: P2P分布式同步
- **rclone**: 多云同步

### 层级2: 定时快照层 (温备份)

| 频率 | 保留数量 | 存储位置 | 加密 |
|------|----------|----------|------|
| 每15分钟 | 96份 (24小时) | VPS本地 | 是 |
| 每小时 | 168份 (7天) | 另一台VPS | 是 |
| 每天 | 30份 (1月) | 阿里云OSS | 是 |
| 每周 | 52份 (1年) | AWS S3 | 是 |

**技术实现:**
- **BorgBackup**: 增量备份+去重+压缩
- **Restic**: 现代备份工具，支持多后端
- **ZFS快照**: 文件系统级快照

### 层级3: 冷备份层 (离线保险箱)

```
┌─────────────────────────────────────────┐
│           冷备份保险箱                    │
├─────────────────────────────────────────┤
│                                         │
│  📦 保险箱1: 加密U盘 (物理隔离)          │
│     位置: 银行保险箱 / 家中保险柜         │
│     更新: 每月1次                        │
│     内容: 核心配置 + 密钥 + 记忆库        │
│                                         │
│  📦 保险箱2: 异地VPS (不同服务商)        │
│     位置: 美国/欧洲VPS                   │
│     更新: 每周1次                        │
│     内容: 完整系统镜像                   │
│                                         │
│  📦 保险箱3: GitHub/GitLab (代码+文档)   │
│     私有仓库 + GPG加密                   │
│     更新: 实时同步                        │
│     内容: 配置文件 + Markdown文档         │
│                                         │
└─────────────────────────────────────────┘
```

---

## 🔐 核心数据保险箱 (Vault)

### 保险箱内容清单

```
📁 vault-core/ (AES-256加密)
├── 🔑 credentials/
│   ├── telegram-bot-tokens.json
│   ├── api-keys.json
│   ├── ssh-private-keys/
│   └── ssl-certificates/
│
├── 🧠 memory/
│   ├── chenpi-memory.sqlite
│   ├── chencu-memory.sqlite
│   ├── cinnamon-memory.sqlite
│   └── luffy-memory.sqlite
│
├── ⚙️  configs/
│   ├── openclaw-main.json
│   ├── openclaw-second.json
│   ├── nginx-configs/
│   └── systemd-services/
│
├── 📄  documents/
│   ├── BILLIONS_BOTS.md
│   ├── RISKCONTROL.md
│   ├── AGENTS.md
│   └── EMERGENCY_RESCUE.md
│
└── 🔧  scripts/
    ├── deployment-scripts/
    ├── backup-scripts/
    └── recovery-scripts/
```

### 加密方案

**工具选择:**
- **GPG**: 非对称加密，适合密钥管理
- **Age**: 现代加密工具，简单易用
- **VeraCrypt**: 全盘加密，适合冷备份

**实施:**
```bash
# 创建加密保险箱
gpg --symmetric --cipher-algo AES256 --compress-algo 2 \
    --output vault-core.tar.gz.gpg vault-core/

# 分割保险箱 (Shamir's Secret Sharing)
# 3-of-5方案: 5个片段，任意3个可恢复
ssss-split -t 3 -n 5 -w vault-key
```

---

## 🔄 自动化备份流程

### 实时同步 (Continuous)

```bash
#!/bin/bash
# /root/.openclaw/.pi/continuous-sync.sh

WATCH_DIRS=(
    "/root/.openclaw/workspace"
    "/root/.openclaw/openclaw.json"
    "/root/.openclaw/memory"
)

# inotify监控文件变化
inotifywait -m -r -e modify,create,delete \
    "${WATCH_DIRS[@]}" \
    --format '%w%f %e' |
while read file event; do
    # 触发增量备份
    rclone sync $file remote:backups/realtime/
    
    # 记录变更日志
    echo "$(date): $file $event" >> /var/log/bot-sync.log
done
```

### 定时快照 (Scheduled)

```bash
#!/bin/bash
# /root/.openclaw/.pi/snapshot-backup.sh

# BorgBackup配置
export BORG_REPO="/backups/borg"
export BORG_PASSPHRASE="$(cat /root/.borg-password)"

# 创建快照
borg create ::'{hostname}-{now}' \
    /root/.openclaw \
    /etc/nginx \
    /var/www \
    --exclude '*.log' \
    --exclude '*.tmp' \
    --compression zstd,15

# 清理旧备份
borg prune --keep-within 1d --keep-daily 7 --keep-weekly 4 --keep-monthly 12

# 同步到云端
rclone sync $BORG_REPO remote:borg-backups/
```

### 冷备份 (Cold Storage)

```bash
#!/bin/bash
# /root/.openclaw/.pi/cold-backup.sh (每月运行)

# 创建完整镜像
tar czf /tmp/cold-backup-$(date +%Y%m).tar.gz \
    /root/.openclaw \
    /etc/nginx \
    /var/www \
    --exclude='*.log'

# GPG加密
gpg --symmetric --cipher-algo AES256 \
    --output /vault/cold-backup-$(date +%Y%m).tar.gz.gpg \
    /tmp/cold-backup-$(date +%Y%m).tar.gz

# 分片 (每个500MB)
split -b 500M \
    /vault/cold-backup-$(date +%Y%m).tar.gz.gpg \
    /vault/chunks/backup-$(date +%Y%m).part-

# 分发到多个位置
rclone copy /vault/chunks/ remote1:cold-backup/
rclone copy /vault/chunks/ remote2:cold-backup/
rsync -av /vault/chunks/ /mnt/encrypted-usb/
```

---

## 🚨 灾难恢复预案 (DRP)

### 场景1: 单Bot故障 (RTO: 5分钟)

```
故障: 路飞离线
├── 检测: 心跳监控告警
├── 诊断: 自动检查进程/端口
├── 恢复: 自动重启服务
├── 验证: 健康检查通过
└── 通知: 发送恢复报告
```

**自动化脚本:**
```bash
# /root/.openclaw/.pi/auto-recovery.sh
if ! curl -f http://localhost:18791/status; then
    systemctl restart openclaw-luffy
    sleep 5
    if curl -f http://localhost:18791/status; then
        echo "自动恢复成功" | telegram-notify
    else
        echo "自动恢复失败，需人工干预" | telegram-notify
    fi
fi
```

### 场景2: VPS宕机 (RTO: 30分钟)

```
故障: VPS无法访问
├── 检测: 外部监控告警
├── 切换: 启动备用VPS
├── 恢复: 从冷备份恢复数据
├── 同步: 同步最新配置
├── 验证: 服务全部正常
└── 更新: 修改DNS指向新IP
```

### 场景3: 数据损坏 (RPO: 15分钟)

```
故障: 数据文件损坏
├── 检测: 校验和验证失败
├── 定位: 确定损坏范围
├── 恢复: 从15分钟前快照恢复
├── 验证: 数据完整性检查
└── 审计: 分析损坏原因
```

### 场景4: 全面灾难 (RTO: 4小时, RPO: 1小时)

```
故障: 机房故障/自然灾害
├── 检测: 多地点监控确认
├── 启动: 异地灾备中心
├── 恢复: 从冷备份+云端恢复
├── 重建: 重新部署所有服务
├── 验证: 全功能测试
├── 切换: 全局DNS切换
└── 复盘: 事后分析改进
```

**完整恢复手册:** `EMERGENCY_RECOVERY_PLAYBOOK.md`

---

## 📊 备份验证与审计

### 每日自动验证

```bash
#!/bin/bash
# /root/.openclaw/.pi/backup-verify.sh

# 验证备份完整性
borg verify ::latest

# 随机抽取恢复测试
borg extract ::latest --stdout > /dev/null

# 云端备份校验
rclone check local:/backups/ remote:backups/

# 生成验证报告
borg info ::latest > /var/log/backup-report-$(date +%Y%m%d).txt
```

### 月度演练

| 演练项目 | 频率 | 负责人 | 验证内容 |
|----------|------|--------|----------|
| 单文件恢复 | 每周 | 路飞 | 随机恢复1个文件 |
| 完整站点恢复 | 每月 | 肉桂 | 在测试环境恢复 |
| 跨VPS迁移 | 每季 | 陈醋 | 迁移到备用VPS |
| 冷备份恢复 | 每半年 | 船长 | 从U盘恢复数据 |
| 全面灾难演练 | 每年 | 全员 | 模拟机房故障 |

---

## 💰 成本预算

| 项目 | 月费用 | 年费用 | 必要性 |
|------|--------|--------|--------|
| 阿里云OSS (500GB) | ¥60 | ¥720 | ⭐⭐⭐⭐⭐ |
| AWS S3 (100GB冷备) | $2 | ¥170 | ⭐⭐⭐⭐⭐ |
| 备用VPS (1核2G) | $5 | ¥430 | ⭐⭐⭐⭐ |
| 加密U盘 (1TB) | ¥200一次性 | - | ⭐⭐⭐ |
| 银行保险箱 | ¥300/年 | ¥300 | ⭐⭐ |
| **总计** | **~¥150/月** | **~¥1800/年** | - |

---

## 📝 同步清单 (需更新至BILLIONS_BOTS.md)

### 新增条款: 数据保护与灾难恢复

```markdown
## 第七章: 数据保护与灾难恢复 (Data Protection & DR)

### 7.1 备份义务
- 所有Bot必须执行3-2-1-1-0备份策略
- 核心数据实时同步，普通数据定时备份
- 每月进行恢复演练

### 7.2 数据分级
- 🔴 核心数据: 配置、密钥、记忆库 (实时备份)
- 🟡 重要数据: 文档、代码、内容 (每小时备份)
- 🟢 普通数据: 日志、缓存 (每日备份)

### 7.3 灾难恢复
- RTO (恢复时间目标): 核心服务5分钟，全面恢复4小时
- RPO (恢复点目标): 核心数据15分钟，普通数据24小时
- 每季度进行DR演练

### 7.4 责任分工
- 路飞: VPS备份、网站备份、自动化脚本
- 肉桂: 监控告警、跨Bot同步、云端备份
- 陈醋: 审计日志、合规检查、冷备份管理
- 陈皮: 本地备份、Mac端数据保护
```

---

## ⚡ 立即行动

### 今天完成:
- [ ] 配置实时同步 (rsync/rclone)
- [ ] 设置BorgBackup定时任务
- [ ] 创建加密保险箱 (GPG)
- [ ] 部署自动化监控脚本

### 本周完成:
- [ ] 配置阿里云OSS云端备份
- [ ] 设置AWS S3异地备份
- [ ] 购买加密U盘 (冷备份)
- [ ] 编写完整恢复手册

### 本月完成:
- [ ] 首次全面恢复演练
- [ ] 优化备份策略
- [ ] 更新BILLIONS_BOTS.md
- [ ] 培训所有Bot操作流程

---

**制定: 路飞 (@MonkeyDuffyBot)**
**审核: 待陈醋确认后纳入基本法**
**版本: v2.0**
**日期: 2026-02-22**

*宁可千日无灾，不可一日不备*