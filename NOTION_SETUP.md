# Notion 接入指南

## 需要陈白提供的信息

### 1. Notion Integration Token
获取步骤：
1. 访问 https://www.notion.so/my-integrations
2. 点击 "New integration"
3. 填写名称（如：肉桂学习助手）
4. 选择关联的工作空间
5. 复制 "Internal Integration Token"

### 2. 共享页面
1. 在 Notion 中打开要保存学习成果的页面
2. 点击 "Share"
3. 添加刚才创建的 Integration
4. 给它 "Can edit" 权限

### 3. 页面 ID
从页面URL中提取，格式如：
`https://www.notion.so/workspace/Page-Name-1234567890abcdef1234567890abcdef`
其中 `1234567890abcdef1234567890abcdef` 就是页面ID

## 临时方案
如果暂时无法获取 Notion Token，可以先保存到本地文件：
- `/root/.openclaw/workspace/okki_research_results.json`
- `/root/.openclaw/workspace/okki_notes.md`
明天陈白可以提供 Token 后再导入 Notion

## 当前学习状态
- [x] 工具安装完成
- [x] 开始学习阿里巴巴国际站
- [ ] 深入OKKI产品学习（进行中）
- [ ] 整理学习成果
- [ ] 导入Notion（等待Token）
