# BOT_DASHBOARD.md

> **Billions Bots 总看板** — 四Bot集中监控面板
>
> 更新时间: 2026-02-22 09:05 AM (Asia/Shanghai)  
> 责任人: 陈醋 (RiskControl Director / 政勤大后方)  
> 位置: `~/.openclaw-second/workspace/BOT_DASHBOARD.md`

---

## 📊 四Bot实时状态

| Bot | Telegram | 位置 | 端口 | 状态 | 会话大小 | 消息数 | Token(今日) |
|-----|----------|------|------|------|----------|--------|-------------|
| 🧠 **陈醋** | @DramaEaterBot | 本地 | 18790 | 🟢 活跃 | 115k | - | 109k in / 13k out |
| ⚡ **陈皮** | @WorryKillerBot | 本地 | 18789 | 🟢 运行中 | 2.4M | 336 | ~250k(累计) |
| 🧭 **肉桂** | @CinnamonHealerBot | VPS | 18789 | 🟢 运行中 | 490K | 157 | ~120k(累计) |
| 🧪 **路飞** | @MonkeyDuffyBot | VPS | 18791 | 🟡 待机 | - | - | - |

**当前在线**: 4/4 ✅  
**上下文占用**: 44% (🟢 正常)

---

## 📚 核心文档同步状态

### 共享文档 (所有Bot一致)

| 文档 | 陈皮 | 陈醋 | 肉桂 | 路飞 | 说明 |
|------|------|------|------|------|------|
| **BILLIONS_BOTS.md** | ✅ | ✅ | ✅ | ✅ | 基本法 |
| **RISKCONTROL.md** | ✅ | ✅ | ✅ | ✅ | 风控总章程 |
| **USER.md** | ✅ | ✅ | ✅ | ✅ | 陈白背景目标 |
| **HEARTBEAT.md** | ✅ | ✅ | ✅ | ✅ | 健康监控任务 |
| **BOT_DASHBOARD.md** | ✅ | ✅ | ✅ | ✅ | 总看板 |
| **TOOLS.md** | ✅ | ✅ | ✅ | ✅ | 工具说明 |
| **BOOTSTRAP.md** | ✅ | ❌ | ✅ | ✅ | 启动指南 |
| **DAILY_TASKS.md** | ✅ | ✅ | ✅ | ✅ | 每日任务清单 |
| **MEMORY.md** | ✅ | ✅ | ✅ | ✅ | Memory管理说明 |

### Bot专属文档 (各自维护)

| 文档 | 陈皮 | 陈醋 | 肉桂 | 路飞 |
|------|------|------|------|------|
| **AGENTS.md** | 陈皮角色 | 陈醋角色 | 肉桂角色 | 路飞角色 |
| **SOUL.md** | 通用 | 陈醋-specific | 肉桂-specific | 路飞-specific |
| **IDENTITY.md** | 陈皮身份 | 陈醋身份 | 肉桂身份 | 路飞身份 |

**同步责任人**: 陈醋 (政勤大后方)

---

## 🧠 Memory 状态

### 四Bot Memory 数据库

| Bot | 位置 | 文件 | 大小 | 状态 | 备份 |
|-----|------|------|------|------|------|
| 🧠 **陈醋** | `~/.openclaw-second/.openclaw/memory/` | main.sqlite | 68K | 🟢 活跃 | ✅ |
| ⚡ **陈皮** | `~/.openclaw/memory/` | main.sqlite | 68K | 🟢 活跃 | ✅ |
| 🧭 **肉桂** | `/root/.openclaw/memory/` | main.sqlite | 68K | 🟢 活跃 | ✅ |
| 🧪 **路飞** | `/root/.openclaw-luffy/memory/` | - | - | 🟡 未激活 | - |

### Memory 说明
- **用途**: 语义记忆系统，存储文档内容和会话历史
- **备份**: 已纳入每日备份 (保留最近2个版本)
- **大小监控**: 当前正常 (< 10MB)
- **重要**: 各Bot Memory 独立，重要信息必须写入 Markdown 同步

**详见**: `MEMORY.md`

---

## 🤖 各Bot LLM API 配置

### 配置概览

| Bot | 主模型 | 备用模型 | API来源 | 状态 |
|-----|--------|----------|---------|------|
| 陈皮 | kimi-k2.5 | MiniMax-M2.5 | Nexus | 🟢 共享配置 |
| 陈醋 | kimi-k2.5 | MiniMax-M2.5 | Nexus | 🟢 共享配置 |
| 肉桂 | kimi-k2.5 | MiniMax-M2.5 | Nexus | 🟢 共享配置 |
| 路飞 | kimi-k2.5 | MiniMax-M2.5 | Nexus | 🟢 共享配置 |

**⚠️ 注意**: 四Bot共享相同的API Keys

### API 详细信息

**主API: Nexus Kimi**
- Provider: nexus_cc_kimi25
- BaseURL: `https://nexusacc.itssx.com/api/claude_code/cc_kimi25`
- API Key: `sk-9733e379...` (共享)
- 模型: kimi-k2.5 (262k上下文, $0.6/$3 per 1M)

**备用API: Nexus MiniMax**
- Provider: nexus_cc_minimax25
- BaseURL: `https://nexusacc.itssx.com/api/claude_code/cc_minimax21`
- API Key: `sk-353e6123...` (共享)
- 模型: MiniMax-M2.5 FREE (1M上下文, $0.3/$1.2 per 1M)

---

## 💰 今日消耗汇总

**API成本估算 (四Bot共享API)**

| Bot | 主模型 | Input Tokens | Output Tokens | 估算成本 |
|-----|--------|--------------|---------------|----------|
| 陈醋 | kimi-k2.5 | 109k | 13k | ~$0.10 |
| 陈皮 | kimi-k2.5 | ~250k(累计) | ~500 | ~$0.15 |
| 肉桂 | kimi-k2.5 | ~120k(累计) | ~350 | ~$0.07 |
| 路飞 | - | - | - | $0 |
| **总计** | - | **~479k** | **~13.8k** | **~$0.32** |

---

## 🎯 分工与任务

| Bot | 角色 | 群聊行为 | 当前任务 | 状态 |
|-----|------|----------|----------|------|
| 陈醋 | 风控+政勤 | - | 文档同步、监控四Bot | 🟢 执行中 |
| 陈皮 | 高频执行 | 活跃响应 | 等待销售辅助任务 | 🟡 待命 |
| 肉桂 | 策略与长期 | 潜水模式 | 等待商业模型推演 | 🟡 待命 |
| 路飞 | 突破实验 | - | 等待日入300美金实验 | 🟡 待命 |

---

## 🚨 监控告警

| 指标 | 警告阈值 | 危险阈值 | 当前 |
|------|----------|----------|------|
| 上下文占用 | >80% | >95% | 44% 🟢 |
| 会话文件 | >10M | >50M | 最大2.4M 🟢 |
| 消息数 | >500 | >1000 | 336 🟢 |
| Bot离线 | >1min | >5min | 0 🟢 |
| API成本/日 | >$1 | >$5 | $0.32 🟢 |
| 文档同步 | - | - | 全部同步 🟢 |

---

## 🔄 同步机制

### 自动同步脚本
- **位置**: `~/.openclaw-second/.pi/sync_docs.sh`
- **频率**: 基本法更新时执行
- **范围**: 7个核心共享文档
- **责任人**: 陈醋

### 同步清单
### 自动同步机制 (已启用)

**同步脚本**: `~/.openclaw-second/.pi/auto_sync.sh`
- **频率**: 每5分钟自动执行
- **检测**: 文件哈希变化检测（仅同步有更新的文件）
- **日志**: `~/.openclaw-second/.pi/auto_sync.log`

**状态检查**: `~/.openclaw-second/.pi/check_sync_status.sh`

**同步文档列表**:
1. BILLIONS_BOTS.md (基本法)
2. RISKCONTROL.md (风控)
3. USER.md (用户背景)
4. HEARTBEAT.md (健康任务)
5. BOT_DASHBOARD.md (总看板)
6. TOOLS.md (工具)
7. BOOTSTRAP.md (启动)
8. DAILY_TASKS.md (每日任务)
9. MEMORY.md (Memory管理)

**原则**: 更新任意Bot的共享文档，5分钟内自动同步到所有Bot

---

### 专属文档 (各Bot独立维护)

- **AGENTS.md** — 各Bot角色定义（不同内容）
- **SOUL.md** — 各Bot性格灵魂（不同内容）
- **IDENTITY.md** — 各Bot身份信息（不同内容）

---

*本看板为 Billions Bots 唯一消耗监控面板。*
*最后更新: 2026-02-22 11:00 AM*
