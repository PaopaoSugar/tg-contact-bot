# 快速启动指南

## 📋 前置准备

### 1. 创建 Telegram Bot
1. 打开 Telegram，搜索 `@BotFather`
2. 发送 `/newbot` 创建机器人
3. 按提示设置名称和用户名
4. **保存 Bot Token**（类似：`123456:ABC-DEF1234ghIkl-zyx57W2v1u123ew11`）

### 2. 获取你的 Telegram ID
1. 搜索 `@userinfobot`
2. 向它发送任意消息
3. **保存你的 ID**（一串数字，如：`123456789`）

## 🚀 启动步骤

### Step 1: 配置环境变量
```bash
cd D:\cc\tg-contact-bot
copy .env.example .env
notepad .env
```

**编辑 .env 文件：**
```env
BOT_TOKEN=粘贴你的Bot_Token
ADMIN_IDS=粘贴你的Telegram_ID
WEB_USERNAME=admin
WEB_PASSWORD=admin123
SECRET_KEY=随便改一个复杂字符串
```

### Step 2: 启动 Docker
```bash
docker-compose up -d --build
```

### Step 3: 访问后台
浏览器打开：http://localhost:5000

- 用户名：`admin`
- 密码：`admin123`（或你设置的密码）

## ✅ 测试流程

### 1. 测试用户发消息
1. 在 Telegram 中搜索你的 Bot（使用你创建时的用户名）
2. 点击 `Start` 或发送 `/start`
3. 发送一条消息，例如：`你好，我想咨询一下`
4. 你（管理员）应该会在 Telegram 收到通知

### 2. 测试管理员回复
1. 管理员直接回复刚才收到的消息
2. 用户会收到你的回复

### 3. 测试关键词过滤
1. 登录 Web 后台 http://localhost:5000
2. 点击左侧"关键词管理"
3. 添加关键词：`广告`、`加群`、`兼职` 等
4. 让用户发送包含这些关键词的消息
5. 在"拦截记录"中查看被过滤的消息

## 📊 Web 后台功能

- **仪表盘**：查看统计数据（用户数、消息数、拦截率等）
- **关键词管理**：添加/删除/启用/禁用过滤关键词
- **聊天记录**：查看所有用户消息
- **拦截记录**：查看被关键词过滤的消息
- **用户管理**：拉黑/解除拉黑用户

## 🛠️ 常用命令

```bash
# 查看日志
docker-compose logs -f

# 停止服务
docker-compose down

# 重启服务
docker-compose restart

# 重新构建
docker-compose up -d --build
```

## 📱 使用场景

### 场景 1：客户咨询
1. 客户在 Telegram 找到你的 Bot
2. 客户发送咨询消息
3. 如果不包含广告关键词，转发给你
4. 你直接回复，自动转发给客户

### 场景 2：过滤垃圾信息
1. 用户发送广告消息（如："加群领红包"）
2. 系统自动检测关键词"加群"
3. 消息被拦截，不会打扰你
4. 在后台"拦截记录"中可以查看

### 场景 3：拉黑用户
1. 登录 Web 后台
2. 进入"用户管理"
3. 点击某用户的"拉黑"按钮
4. 该用户将无法再发送消息

## 🔧 故障排查

### Bot 没反应？
```bash
# 检查日志
docker-compose logs -f tg-bot

# 常见原因：
# 1. Bot Token 错误
# 2. 没有发送 /start
# 3. Docker 没启动
```

### 收不到转发消息？
```bash
# 检查配置
cat .env | grep ADMIN_IDS

# 确保：
# 1. ADMIN_IDS 填的是你的 Telegram ID
# 2. 你向 Bot 发送过 /start
# 3. 消息没被关键词过滤
```

### 后台打不开？
```bash
# 检查端口
netstat -ano | findstr :5000

# 确保：
# 1. 端口 5000 没被占用
# 2. Docker 容器在运行
# 3. 浏览器访问 http://localhost:5000
```

## 🎯 下一步

项目运行成功后，你可以：

1. **优化关键词库** - 添加更多垃圾消息关键词
2. **自定义界面** - 修改 `web/templates/` 下的 HTML 文件
3. **部署到服务器** - 使用真实域名和 HTTPS
4. **扩展功能** - 添加自动回复、消息模板等

详细部署指南请查看 [DEPLOY.md](DEPLOY.md)

---

🎉 **祝你使用愉快！如有问题，请检查日志或查看文档。**
