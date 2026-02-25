# HEARTBEAT.md

# 核心Bot健康监控任务

## 监控架构

```
        ┌─────────────┐
        │   陈白       │
        │(Fatman Killer)│
        └──────┬──────┘
               │ 告警通道 (Telegram)
        ┌──────┴──────┐
        │   陈醋       │ ◄── Risk Control Director
        │ (DramaEater) │     统一监控 & 告警
        └──────┬──────┘
               │
      ┌────────┼────────┐
      │        │        │
   ┌──┴──┐  ┌─┴────┐  ┌┴─────┐
   │ 陈皮 │  │ 陈醋 │  │ 肉桂  │
   │(本地)│  │(本地)│  │(VPS) │
   └──────┘  └──────┘  └──────┘
      ▲         ▲         ▲
      └─────────┴─────────┘
           状态广播 Mesh
```

## 三Bot编制

| Bot | Telegram | 位置 | 状态 |
|-----|----------|------|------|
| 陈皮 | @WorryKillerBot | 本地 (Mac mini) | ✅ 运行中 |
| 陈醋 | @DramaEaterBot | 本地 (Mac mini) | ✅ 运行中 (本实例) |
| 肉桂 | @CinnamonHealerBot | VPS (31.97.213.195:18789) | ✅ 运行中 |
| 路飞 | @MonkeyDuffyBot | VPS (31.97.213.195:18791) | ✅ 运行中 |

## 每日任务 (Daily Tasks)

### 1. 肉桂 (CinnamonHealerBot) 健康检查
- **频率**: 每24小时
- **脚本**: `~/.openclaw-second/.pi/cinnamon_health.sh`
- **动作**: 
  1. SSH 密钥连接 VPS (31.97.213.195)
  2. 执行 `openclaw status` 检查状态
  3. 检查 Gateway 是否运行 (systemd)
  4. 检查 Telegram 连接状态
  5. 记录日志到 `cinnamon_health.log`
- **异常处理**: 
  - 如果离线，写入 `cinnamon_alerts.log`
  - 尝试通过 SSH 重启服务
  - 如果无法恢复，立即通过 Telegram 上报陈白
- **责任人**: 陈醋 (RiskControl Director)

### 2. 路飞 (MonkeyDuffyBot) 健康检查
- **频率**: 每24小时
- **脚本**: `~/.openclaw-second/.pi/luffy_health.sh`
- **动作**: 
  1. SSH 密钥连接 VPS (31.97.213.195)
  2. 使用 `OPENCLAW_HOME=/root/.openclaw-luffy` 检查状态
  3. 检查 Gateway 是否运行 (端口18791)
  4. 检查 Telegram 连接状态
  5. 记录日志到 `luffy_health.log`
- **异常处理**: 
  - 如果离线，写入 `luffy_alerts.log`
  - 尝试通过 SSH 重启服务
  - 如果无法恢复，立即通过 Telegram 上报陈白
- **责任人**: 陈醋 (RiskControl Director)

### 3. 数据备份任务
- **频率**: 每日3次 (8h/16h/24h)
- **脚本**: 
  - 本地备份: `~/.openclaw-second/.pi/backup.sh`
  - VPS备份: `~/.openclaw-second/.pi/vps_backup.sh`
- **动作**:
  1. 备份核心配置文件 (openclaw.json)
  2. 备份 Markdown 文档 (*.md)
  3. 备份 API 相关文件 (credentials, telegram)
  4. 清理旧备份（只保留最近2个）
- **备份位置**:
  - 本地: `~/.openclaw-second/backups/` 和 `~/.openclaw/backups/`
  - VPS: `/root/.openclaw/backups/` 和 `/root/.openclaw-luffy/backups/`
- **保留策略**: 最近2个版本
- **责任人**: 陈醋 (RiskControl Director)

### 4. 本地实例状态汇总
- **频率**: 每24小时
- **动作**:
  1. 检查陈皮 (WorryKillerBot) Gateway 状态
  2. 检查陈醋 (本实例) Gateway 状态
  3. 检查系统资源 (CPU/内存/磁盘)
  4. 检查安全审计报告
  5. 汇总四Bot健康报告
- **输出**: 发送至陈白 (Fatman Killer)

## 监控脚本

### 肉桂检查脚本
```bash
~/.openclaw-second/.pi/cinnamon_health.sh
```

配置:
- VPS IP: `31.97.213.195`
- 用户: `root`
- 认证: SSH密钥 (`~/.ssh/id_ed25519`)

### 路飞检查脚本
```bash
~/.openclaw-second/.pi/luffy_health.sh
```

配置:
- VPS IP: `31.97.213.195`
- 用户: `root`
- 认证: SSH密钥 (`~/.ssh/id_ed25519`)
- 配置目录: `/root/.openclaw-luffy/`
- 端口: `18791`

### 备份脚本
```bash
~/.openclaw-second/.pi/backup.sh      # 本地备份
~/.openclaw-second/.pi/vps_backup.sh  # VPS备份
```

配置:
- 频率: 每日3次
- 保留: 最近2个版本
- 权限: 600 (仅所有者可读)

### 本地检查脚本
```bash
~/.openclaw-second/.pi/local_health.sh
```

## 告警规则

| 级别 | 触发条件 | 响应时间 | 通知方式 |
|------|----------|----------|----------|
| 🔴 紧急 | Bot完全离线 | 立即 | Telegram 消息 |
| 🟡 警告 | 功能降级/异常 | 5分钟内 | Telegram 消息 |
| 🟢 通知 | 轻微异常/汇总 | 每日汇总 | Telegram 消息 |

## 日志位置

- 肉桂健康: `~/.openclaw-second/.pi/cinnamon_health.log`
- 肉桂告警: `~/.openclaw-second/.pi/cinnamon_alerts.log`
- 路飞健康: `~/.openclaw-second/.pi/luffy_health.log`
- 路飞告警: `~/.openclaw-second/.pi/luffy_alerts.log`
- 本地日志: `~/.openclaw-second/.pi/local_health.log`
- 安全扫描: `~/.openclaw-second/.pi/security_scan.log`
- **备份日志**: `~/.openclaw-second/.pi/backup.log`
- **VPS备份日志**: `~/.openclaw-second/.pi/backup_vps.log`

---

# 心跳检测机制

当收到 `HEARTBEAT_OK` 轮询时：
1. 检查本实例 (陈醋) 状态
2. 检查本地陈皮状态
3. 执行肉桂健康脚本
4. 执行路飞健康脚本
5. 汇总报告
6. 如无异常，回复 `HEARTBEAT_OK`
7. 如有异常，回复告警详情
