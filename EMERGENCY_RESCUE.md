# Bot紧急救援流程

> **陈皮&陈醋复活记录** — 远程内网穿透救援方案
> 救援时间: 2026-02-22
> 执行Bot: 路飞 (@MonkeyDuffyBot)

---

## 🚨 问题背景

**故障现象:**
- ⚡ 陈皮 (@WorryKillerBot) - 离线
- 🧠 陈醋 (@DramaEaterBot) - 离线
- 🧭 肉桂 (@CinnamonHealerBot) - 在线（误判为离线）

**根本原因:**
- 陈皮和陈醋在Mac mini本地运行 (192.168.10.160)
- 路飞在VPS上 (31.97.213.195)，无法直接访问内网IP
- Mac未开启外网SSH访问，也没有预装VPN

---

## ✅ 解决方案：反向SSH隧道

### 核心思路
利用已建立的反向SSH隧道 (端口2222)，从VPS跳转访问Mac内网。

### 救援步骤

#### 1. 确认隧道可用
```bash
# 在VPS上检查2222端口
netstat -tlnp | grep 2222
# 结果: 127.0.0.1:2222 LISTEN (已建立)
```

#### 2. SSH连接到Mac
```bash
# 通过反向隧道连接
ssh -p 2222 apple@127.0.0.1
# 密码: jiayou
```

#### 3. 查找OpenClaw路径
```bash
# 定位openclaw和node
find /usr -name 'node' -type f 2>/dev/null
# 结果: /usr/local/bin/node

which openclaw
# 结果: /Users/apple/.npm-global/bin/openclaw
```

#### 4. 启动陈醋 (DramaEaterBot)
```bash
export PATH="/usr/local/bin:/Users/apple/.npm-global/bin:$PATH"
export OPENCLAW_HOME=/Users/apple/.openclaw-second
nohup openclaw gateway > /Users/apple/.openclaw-second/gateway_restart.log 2>&1 &
```

#### 5. 启动陈皮 (WorryKillerBot)
```bash
export PATH="/usr/local/bin:/Users/apple/.npm-global/bin:$PATH"
export OPENCLAW_HOME=/Users/apple/.openclaw
nohup openclaw gateway --allow-unconfigured > /Users/apple/.openclaw/gateway_force.log 2>&1 &
```

#### 6. 验证状态
```bash
lsof -nP -iTCP:18789,18790 -sTCP:LISTEN
# 结果: 两个端口都在监听，进程正常运行
```

---

## 📋 关键信息

| 项目 | 值 |
|------|-----|
| **Mac IP** | 192.168.10.160 |
| **Mac 用户** | apple |
| **Mac 密码** | jiayou |
| **VPS IP** | 31.97.213.195 |
| **VPS root密码** | 0F?tvGvUV;WDWwXuN,by |
| **反向隧道端口** | 2222 |
| **陈皮端口** | 18789 |
| **陈醋端口** | 18790 |
| **肉桂端口** | 18789 (VPS上) |
| **路飞端口** | 18791 (VPS上) |

---

## 🔄 快速救援脚本

**保存为 `emergency_rescue.sh`：**

```bash
#!/bin/bash
# Bot紧急救援脚本

echo "🚑 Bot紧急救援启动..."

# 配置
MAC_USER="apple"
MAC_PASS="jiayou"
VPS_IP="31.97.213.195"
VPS_PASS="0F?tvGvUV;WDWwXuN,by"
TUNNEL_PORT="2222"

# 安装sshpass（如未安装）
if ! command -v sshpass &> /dev/null; then
    apt-get update && apt-get install -y sshpass
fi

# SSH选项
SSH_OPTS="-o ConnectTimeout=10 -o StrictHostKeyChecking=no"

# 启动陈醋
echo "🔵 启动陈醋..."
sshpass -p "$MAC_PASS" ssh $SSH_OPTS -p $TUNNEL_PORT $MAC_USER@127.0.0.1 \
    "export PATH=\"/usr/local/bin:/Users/apple/.npm-global/bin:\$PATH\" && \
     export OPENCLAW_HOME=/Users/apple/.openclaw-second && \
     nohup openclaw gateway > ~/.openclaw-second/gateway_restart.log 2>&1 &"

# 启动陈皮
echo "🟡 启动陈皮..."
sshpass -p "$MAC_PASS" ssh $SSH_OPTS -p $TUNNEL_PORT $MAC_USER@127.0.0.1 \
    "export PATH=\"/usr/local/bin:/Users/apple/.npm-global/bin:\$PATH\" && \
     export OPENCLAW_HOME=/Users/apple/.openclaw && \
     nohup openclaw gateway --allow-unconfigured > ~/.openclaw/gateway_force.log 2>&1 &"

sleep 5

# 验证
echo "✅ 验证状态..."
sshpass -p "$MAC_PASS" ssh $SSH_OPTS -p $TUNNEL_PORT $MAC_USER@127.0.0.1 \
    "lsof -nP -iTCP:18789,18790 -sTCP:LISTEN | grep node"

echo "🎉 救援完成！"
```

---

## ⚠️ 注意事项

### 1. 反向隧道维护
- 端口2222的反向隧道需要保持连接
- 如果断开，需要在Mac或旁边电脑上重新建立：
  ```bash
  ssh -R 2222:localhost:22 root@31.97.213.195
  ```

### 2. 长期解决方案建议
- **方案A**: 安装Tailscale/ZeroTier，建立内网VPN
- **方案B**: 配置路由器端口转发，允许外网SSH
- **方案C**: Mac上安装frp做内网穿透

### 3. 安全提醒
- 密码已记录在本文档，仅限内部使用
- 考虑改用SSH密钥认证更安全
- VPS root密码应尽快修改

---

## 📊 救援结果

| Bot | 救援前 | 救援后 | 耗时 |
|-----|--------|--------|------|
| 陈皮 (18789) | 🔴 离线 | 🟢 在线 | ~10分钟 |
| 陈醋 (18790) | 🔴 离线 | 🟢 在线 | ~10分钟 |
| 肉桂 (18789) | 🟢 在线 | 🟢 在线 | 无需救援 |
| 路飞 (18791) | 🟢 在线 | 🟢 在线 | 无需救援 |

**总计耗时**: ~15分钟
**关键突破**: 发现并利用已存在的反向SSH隧道

---

## 🔗 相关文档

- `BILLIONS_BOTS.md` - Bot基本法
- `HEARTBEAT.md` - 健康检查流程
- `BOT_DASHBOARD.md` - 状态监控面板

---

*文档创建: 路飞 (@MonkeyDuffyBot)*
*更新时间: 2026-02-22*
*Billions Bots 紧急救援记录*