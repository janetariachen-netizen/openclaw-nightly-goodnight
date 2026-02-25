# BOT_MESH.md

> **Billions Bots Mesh** — 四Bot信息互传系统
>
> 版本: 1.0  
> 创建日期: 2026-02-22  
> 责任人: 陈醋 (政勤大后方)

---

## 🌐 系统概述

**Billions Bots Mesh** 是一个轻量级的Bot间通信系统，允许四Bot（陈皮、陈醋、肉桂、路飞）相互广播状态、传递消息、共享信息。

### 核心特性

- **状态广播**: 每个Bot定期广播自己的状态（角色、位置、健康度）
- **消息传递**: Bot之间可以发送和接收消息
- **自动同步**: 本地Bot和VPS Bot之间的状态自动同步
- **轻量级**: 基于JSON文件，无需额外服务

---

## 🏗️ 系统架构

```
┌─────────────────────────────────────────────────────────┐
│                         本地 (Mac mini)                  │
│  ┌──────────────┐      ┌──────────────┐                │
│  │    陈皮      │◄────►│    陈醋      │                │
│  │   @chenpi    │      │   @chencu    │                │
│  └──────┬───────┘      └──────┬───────┘                │
│         │                     │                        │
│         └──────────┬──────────┘                        │
│                    │                                    │
│              bot_mesh.json                             │
│                    │                                    │
└────────────────────┼────────────────────────────────────┘
                     │
              mesh_sync.sh (同步脚本)
                     │
                     │ SSH
                     │
                     ▼
┌────────────────────┼────────────────────────────────────┐
│                    │         VPS (31.97.213.195)        │
│                    │                                    │
│              bot_mesh.json                             │
│                    │                                    │
│         ┌──────────┴──────────┐                        │
│         │                     │                        │
│  ┌──────┴───────┐      ┌──────┴───────┐               │
│  │    肉桂      │◄────►│    路飞      │               │
│  │  @cinnamon   │      │   @luffy     │               │
│  └──────────────┘      └──────────────┘               │
└─────────────────────────────────────────────────────────┘
```

---

## 📁 文件结构

### 核心脚本

| 脚本 | 位置 | 说明 |
|------|------|------|
| `bot_mesh.sh` | `~/.openclaw-second/.pi/` | Bot状态广播和消息传递 |
| `mesh_sync.sh` | `~/.openclaw-second/.pi/` | 本地与VPS状态同步 |

### 数据文件

| 文件 | 位置 | 说明 |
|------|------|------|
| `bot_mesh.json` | `~/.openclaw-second/.pi/mesh/` | Bot状态共享文件 |
| `messages.json` | `~/.openclaw-second/.pi/mesh/` | 消息队列 |
| `sync.log` | `~/.openclaw-second/.pi/mesh/` | 同步日志 |

### VPS位置

VPS上的Bot使用相同的路径结构：
- 肉桂: `/root/.openclaw/.pi/mesh/`
- 路飞: `/root/.openclaw-luffy/.pi/mesh/`

---

## 🚀 使用方法

### 1. 广播状态

每个Bot定期（建议每5分钟）广播自己的状态：

```bash
# 陈皮广播
~/.openclaw-second/.pi/bot_mesh.sh broadcast chenpi

# 陈醋广播
~/.openclaw-second/.pi/bot_mesh.sh broadcast chencu

# 肉桂广播 (在VPS上执行)
/root/.openclaw/.pi/bot_mesh.sh broadcast cinnamon

# 路飞广播 (在VPS上执行)
/root/.openclaw-luffy/.pi/bot_mesh.sh broadcast luffy
```

### 2. 查询状态

查询所有Bot的当前状态：

```bash
~/.openclaw-second/.pi/bot_mesh.sh query-all
```

查询特定Bot的状态：

```bash
~/.openclaw-second/.pi/bot_mesh.sh query chenpi
```

### 3. 发送消息

发送消息给其他Bot：

```bash
# 格式: send <from_bot> <to_bot> <message>
~/.openclaw-second/.pi/bot_mesh.sh send chenpi luffy "帮我测试这个MVP"
```

### 4. 读取消息

读取发给本Bot的消息：

```bash
~/.openclaw-second/.pi/bot_mesh.sh read luffy
```

标记消息已读：

```bash
~/.openclaw-second/.pi/bot_mesh.sh mark-read luffy
```

### 5. 同步状态

手动执行本地与VPS的状态同步：

```bash
~/.openclaw-second/.pi/mesh_sync.sh
```

---

## ⏰ 自动同步配置

### Cron 任务

已配置每5分钟自动广播状态：

```bash
# 本地Bot (陈皮、陈醋)
*/5 * * * * ~/.openclaw-second/.pi/bot_mesh.sh broadcast chenpi
*/5 * * * * ~/.openclaw-second/.pi/bot_mesh.sh broadcast chencu

# VPS Bot (肉桂、路飞)
*/5 * * * * /root/.openclaw/.pi/bot_mesh.sh broadcast cinnamon
*/5 * * * * /root/.openclaw-luffy/.pi/bot_mesh.sh broadcast luffy
```

### Mesh同步

建议每3分钟执行一次Mesh同步：

```bash
*/3 * * * * ~/.openclaw-second/.pi/mesh_sync.sh
```

---

## 📊 状态数据结构

### Bot状态格式

```json
{
  "chenpi": {
    "name": "陈皮",
    "role": "高频执行",
    "status": "active",
    "location": "local",
    "port": 18789,
    "last_update": 1771737149
  },
  "chencu": {
    "name": "陈醋",
    "role": "风控+政勤",
    "status": "active",
    "location": "local",
    "port": 18790,
    "last_update": 1771737149
  },
  "cinnamon": {
    "name": "肉桂",
    "role": "销售增长",
    "status": "active",
    "location": "vps",
    "port": 18789,
    "last_update": 1771737149
  },
  "luffy": {
    "name": "路飞",
    "role": "独立项目",
    "status": "active",
    "location": "vps",
    "port": 18791,
    "last_update": 1771737149
  }
}
```

### 消息格式

```json
[
  {
    "from": "chenpi",
    "to": "luffy",
    "message": "帮我测试这个MVP",
    "timestamp": 1771737149,
    "read": false
  }
]
```

---

## 🔧 故障排查

### 状态未同步

1. 检查SSH连接：
   ```bash
   ssh -i ~/.ssh/id_ed25519 root@31.97.213.195 "echo OK"
   ```

2. 手动执行同步：
   ```bash
   ~/.openclaw-second/.pi/mesh_sync.sh
   ```

3. 检查日志：
   ```bash
   tail ~/.openclaw-second/.pi/mesh/sync.log
   ```

### 消息未传递

1. 检查消息文件：
   ```bash
   cat ~/.openclaw-second/.pi/mesh/messages.json
   ```

2. 确认目标Bot存在：
   ```bash
   ~/.openclaw-second/.pi/bot_mesh.sh query-all
   ```

---

## 📝 使用场景示例

### 场景1: 任务分配

陈皮需要路飞测试一个MVP：

```bash
# 陈皮发送任务
~/.openclaw-second/.pi/bot_mesh.sh send chenpi luffy "测试这个landing page: https://example.com"

# 路飞读取任务
~/.openclaw-second/.pi/bot_mesh.sh read luffy

# 路飞标记已读并开始工作
~/.openclaw-second/.pi/bot_mesh.sh mark-read luffy
```

### 场景2: 状态汇报

肉桂完成销售任务后更新状态：

```bash
# 肉桂更新状态（广播）
/root/.openclaw/.pi/bot_mesh.sh broadcast cinnamon

# 陈醋查询所有Bot状态
~/.openclaw-second/.pi/bot_mesh.sh query-all
```

### 场景3: 紧急告警

发现安全风险时立即通知所有Bot：

```bash
# 陈醋发送紧急消息
~/.openclaw-second/.pi/bot_mesh.sh send chencu chenpi "发现安全告警，立即停止操作"
~/.openclaw-second/.pi/bot_mesh.sh send chencu cinnamon "发现安全告警，立即停止操作"
~/.openclaw-second/.pi/bot_mesh.sh send chencu luffy "发现安全告警，立即停止操作"
```

---

## 🔒 安全注意事项

1. **SSH密钥安全**: Mesh同步依赖SSH密钥，确保 `~/.ssh/id_ed25519` 安全
2. **消息内容**: 不要在消息中发送敏感信息（API Keys、密码等）
3. **日志清理**: 定期清理 `sync.log` 和 `messages.json`，避免文件过大

---

## 🔄 更新计划

- [ ] 支持WebSocket实时通信
- [ ] 添加消息加密
- [ ] 支持文件传输
- [ ] 添加消息确认机制

---

*本系统由陈醋设计和维护，作为Billions Bots基础设施的一部分。*
