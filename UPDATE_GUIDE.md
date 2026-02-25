# OpenClaw 全量更新指南

> **4个Bot全部更新到最新版本**
> 当前最新版本: 2026.2.21-2 (截至2026-02-22)

---

## 📊 更新状态总览

| Bot | 位置 | 当前版本 | 目标版本 | 状态 |
|-----|------|----------|----------|------|
| 🧭 **肉桂** | VPS | 2026.2.21-2 | 2026.2.21-2 | ✅ 已最新 |
| 🧪 **路飞** | VPS | 2026.2.21-2 | 2026.2.21-2 | ✅ 已最新 |
| ⚡ **陈皮** | Mac | ? | 2026.2.21-2 | 🟡 待检查 |
| 🧠 **陈醋** | Mac | ? | 2026.2.21-2 | 🟡 待检查 |

**结论：VPS上的肉桂和路飞已经是最新版！**
**只需更新Mac上的陈皮和陈醋！**

---

## 🚀 Mac上更新陈皮和陈醋 (2选1)

### 方案A: 一键自动脚本 (推荐)

**1. 下载更新脚本**
```bash
curl -o ~/update_openclaw.sh https://raw.githubusercontent.com/[your-repo]/update_all_openclaw.sh
# 或从VPS复制
scp root@31.97.213.195:/root/.openclaw/workspace/update_all_openclaw.sh ~/update_openclaw.sh
```

**2. 执行更新**
```bash
chmod +x ~/update_openclaw.sh
bash ~/update_openclaw.sh
```

**脚本会自动：**
- ✅ 检查当前版本
- ✅ 备份配置
- ✅ 停止服务
- ✅ 更新OpenClaw
- ✅ 重启服务
- ✅ 验证状态

---

### 方案B: 手动更新 (更可控)

**步骤1: 备份配置**
```bash
# 创建备份
mkdir -p ~/openclaw_backup_$(date +%Y%m%d)
cp -r ~/.openclaw ~/openclaw_backup_$(date +%Y%m%d)/chenpi
cp -r ~/.openclaw-second ~/openclaw_backup_$(date +%Y%m%d)/chencu
echo "✅ 备份完成"
```

**步骤2: 停止服务**
```bash
# 停止陈皮
export OPENCLAW_HOME="$HOME/.openclaw"
openclaw gateway stop

# 停止陈醋
export OPENCLAW_HOME="$HOME/.openclaw-second"
openclaw gateway stop

# 确认停止
ps aux | grep openclaw | grep -v grep
# 应该没有openclaw-gateway进程
```

**步骤3: 更新OpenClaw**
```bash
# 全局更新
npm update -g openclaw

# 或指定版本安装
npm install -g openclaw@2026.2.21-2

# 验证版本
openclaw --version
```

**步骤4: 重启服务**
```bash
# 启动陈皮
export OPENCLAW_HOME="$HOME/.openclaw"
nohup openclaw gateway > ~/.openclaw/gateway.log 2>&1 &

# 等待3秒
sleep 3

# 启动陈醋
export OPENCLAW_HOME="$HOME/.openclaw-second"
nohup openclaw gateway > ~/.openclaw-second/gateway.log 2>&1 &

# 等待3秒
sleep 3
```

**步骤5: 验证更新**
```bash
# 检查版本
export OPENCLAW_HOME="$HOME/.openclaw"
openclaw status | grep Update

export OPENCLAW_HOME="$HOME/.openclaw-second"
openclaw status | grep Update

# 检查运行状态
lsof -nP -iTCP:18789,18790 -sTCP:LISTEN
```

---

## 🔄 快速命令参考

### 检查版本
```bash
# 查看最新版本
npm view openclaw version

# 查看本地版本
openclaw --version
```

### 一键完整流程
```bash
# 备份
mkdir -p ~/backup_$(date +%Y%m%d) && cp -r ~/.openclaw ~/.openclaw-second ~/backup_$(date +%Y%m%d)/

# 停止
export OPENCLAW_HOME="$HOME/.openclaw" && openclaw gateway stop
export OPENCLAW_HOME="$HOME/.openclaw-second" && openclaw gateway stop

# 更新
npm update -g openclaw

# 启动
export OPENCLAW_HOME="$HOME/.openclaw" && nohup openclaw gateway > /dev/null 2>&1 &
sleep 3
export OPENCLAW_HOME="$HOME/.openclaw-second" && nohup openclaw gateway > /dev/null 2>&1 &

# 验证
sleep 3 && lsof -nP -iTCP:18789,18790 -sTCP:LISTEN
```

---

## ⚠️ 注意事项

### 1. 更新前必做
- [ ] 备份配置 (`~/.openclaw` 和 `~/.openclaw-second`)
- [ ] 确认当前版本
- [ ] 检查是否有进行中的任务

### 2. 更新失败恢复
```bash
# 如果更新失败，恢复备份
rm -rf ~/.openclaw ~/.openclaw-second
cp -r ~/openclaw_backup_YYYYMMDD/chenpi ~/.openclaw
cp -r ~/openclaw_backup_YYYYMMDD/chencu ~/.openclaw-second

# 重启服务
export OPENCLAW_HOME="$HOME/.openclaw" && openclaw gateway restart
export OPENCLAW_HOME="$HOME/.openclaw-second" && openclaw gateway restart
```

### 3. 常见问题

**Q: 更新后Telegram Bot失效？**
A: 检查 `openclaw.json` 中的token是否保留，如丢失需重新配置。

**Q: 端口被占用？**
A: 使用 `lsof -i:18789` 查找占用进程，用 `kill -9 PID` 终止。

**Q: npm权限不足？**
A: 使用 `sudo npm update -g openclaw` 或修复npm权限。

---

## 📋 更新后检查清单

- [ ] 版本号已更新到最新
- [ ] Gateway服务运行中
- [ ] Telegram连接正常
- [ ] 所有Markdown文档完整
- [ ] 配置文件未丢失
- [ ] 备份文件可正常解压

---

## 🎯 自动化建议

设置每月自动检查更新：
```bash
crontab -e
# 添加：每月1号检查更新
0 9 1 * * npm view openclaw version >> ~/.openclaw/update_check.log
```

---

*文档创建: 路飞 (@MonkeyDuffyBot)*
*更新时间: 2026-02-22*
*最新版本: 2026.2.21-2*