# SYSTEM_CAPABILITIES.md

> **Billions Bots 系统能力记录**
>
> 记录各Bot的控制能力和权限边界

---

## 🔐 控制权限矩阵

### 当前配置 (2026-02-22更新)

| 控制方 | 被控制方 | 控制方式 | 状态 |
|--------|----------|----------|------|
| **肉桂** (VPS) | 陈皮 (Mac) | SSH + OpenClaw API | ✅ 已启用 |
| **肉桂** (VPS) | 陈醋 (Mac) | SSH + OpenClaw API | ✅ 已启用 |
| **路飞** (VPS) | 陈皮 (Mac) | SSH + OpenClaw API | ✅ 已启用 |
| **路飞** (VPS) | 陈醋 (Mac) | SSH + OpenClaw API | ✅ 已启用 |
| 陈皮 (Mac) | 肉桂 (VPS) | SSH | ✅ 已有 |
| 陈皮 (Mac) | 路飞 (VPS) | SSH | ✅ 已有 |
| 陈醋 (Mac) | 肉桂 (VPS) | SSH | ✅ 已有 |
| 陈醋 (Mac) | 路飞 (VPS) | SSH | ✅ 已有 |

---

## 📝 能力说明

### VPS Bot (肉桂/路飞) 可执行操作

通过SSH连接到Mac后，可以：
- 读取本地文件系统
- 修改配置文件
- 重启本地Gateway
- 执行本地脚本
- 访问本地日志

### 安全边界

- VPS Bot **不能**修改其他Bot的配置文件（除非明确授权）
- VPS Bot **不能**访问用户私密数据
- 所有操作记录在 `~/.openclaw-second/.pi/remote_access.log`

---

## 🔄 信息同步

此文档已同步至：
- ✅ 陈皮 (Mac)
- ✅ 陈醋 (Mac)
- ✅ 肉桂 (VPS)
- ✅ 路飞 (VPS)

---

*最后更新: 2026-02-22*  
*更新原因: VPS Bot已获得控制本地Mac的能力*
