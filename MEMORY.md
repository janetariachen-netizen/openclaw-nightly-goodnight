# MEMORY.md

> **Billions Bots Memory 管理说明**
>
> Memory 是 OpenClaw 的语义记忆系统，用于持久化存储和检索信息

---

## 📋 Memory 概述

Memory 系统基于 SQLite 数据库，存储以下信息：
- **文档内容**: 读取过的文件内容分块
- **会话历史**: 重要的对话记录
- **知识片段**: 通过 memory_search 检索的信息

---

## 🤖 四Bot Memory 状态

| Bot | 位置 | 文件 | 大小 | 状态 |
|-----|------|------|------|------|
| 🧠 **陈醋** | `~/.openclaw-second/.openclaw/memory/` | main.sqlite | 68K | 🟢 活跃 |
| ⚡ **陈皮** | `~/.openclaw/memory/` | main.sqlite | 68K | 🟢 活跃 |
| 🧭 **肉桂** | `/root/.openclaw/memory/` | main.sqlite | 68K | 🟢 活跃 |
| 🧪 **路飞** | `/root/.openclaw-luffy/memory/` | - | - | 🟡 未激活 |

---

## 💾 Memory 备份策略

### 备份范围
- **频率**: 每日3次 (与配置/文档同步)
- **文件**: `memory/main.sqlite`
- **保留**: 最近2个版本

### 备份位置
- 本地: `~/.openclaw-second/backups/memory/`
- VPS: `/root/.openclaw/backups/memory/`

### 备份脚本
- 本地: `~/.openclaw-second/.pi/backup.sh`
- VPS: `~/.openclaw-second/.pi/vps_backup.sh`

---

## 🔍 Memory 使用场景

### 1. 记忆检索 (memory_search)
在回答关于以下问题时自动使用：
- 之前的工作内容和决策
- 用户的偏好和背景信息
- 已处理过的任务和结果
- 文档内容和代码片段

### 2. 记忆存储
自动存储：
- 用户明确标记为重要的信息
- 频繁访问的文档内容
- 会话中的关键决策点

### 3. 记忆更新
- Memory 会自动更新，无需手动干预
- 每次会话前自动加载相关记忆
- 长期未访问的内容会自动清理

---

## ⚠️ Memory 注意事项

### 隐私保护
- Memory 存储在本地的 SQLite 数据库中
- 不会上传到云端
- 包含敏感信息，备份时注意权限 (600)

### 容量管理
- 当前每个Bot约 68KB
- 随着使用会增长
- 超过 10MB 时建议清理

### 数据一致性
- 各Bot的 Memory 独立，不共享
- 陈皮不知道陈醋的记忆内容
- 重要信息应通过文档同步

---

## 🔄 Memory 与文档的关系

| 类型 | 用途 | 同步方式 |
|------|------|----------|
| **Memory** | 临时记忆、快速检索 | 不跨Bot同步 |
| **Markdown** | 长期知识、规则定义 | 通过 `sync_docs.sh` 同步 |
| **配置** | 系统设置 | 手动配置 |

**原则**: 重要信息必须写入 Markdown 文档，不能仅依赖 Memory

---

## 🛠️ Memory 维护命令

### 检查 Memory 大小
```bash
ls -lh ~/.openclaw-second/.openclaw/memory/main.sqlite
```

### 查看 Memory 表结构
```bash
sqlite3 ~/.openclaw-second/.openclaw/memory/main.sqlite ".schema"
```

### 备份 Memory
```bash
cp ~/.openclaw-second/.openclaw/memory/main.sqlite \
   ~/.openclaw-second/backups/memory/main.sqlite.$(date +%Y%m%d_%H%M%S).bak
```

---

## 📊 Memory 监控

监控指标：
- [ ] 单个 Memory 文件 < 10MB
- [ ] 备份正常执行
- [ ] 无损坏提示

---

*本说明由陈醋维护，随 Billions Bots 基本法更新。*
