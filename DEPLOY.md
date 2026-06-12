# TG Contact Bot - 部署指南

## 快速开始

### 1. 获取 Bot Token

1. 在 Telegram 中找到 [@BotFather](https://t.me/BotFather)
2. 发送 `/newbot` 创建新机器人
3. 按提示设置机器人名称和用户名
4. 获取 Bot Token（格式：`123456:ABC-DEF1234ghIkl-zyx57W2v1u123ew11`）

### 2. 获取管理员 ID

1. 在 Telegram 中找到 [@userinfobot](https://t.me/userinfobot)
2. 向它发送任意消息
3. 它会回复你的 Telegram ID

### 3. 配置项目

```bash
cd D:\cc\tg-contact-bot

# 复制配置文件
cp .env.example .env

# 编辑 .env 文件，填入你的配置
notepad .env
```

**必须配置的项目：**

```env
# 你的 Bot Token
BOT_TOKEN=123456:ABC-DEF1234ghIkl-zyx57W2v1u123ew11

# 管理员 Telegram ID（多个用逗号分隔）
ADMIN_IDS=123456789,987654321

# 后台登录账号
WEB_USERNAME=admin
WEB_PASSWORD=your_secure_password

# 密钥（建议修改）
SECRET_KEY=your-random-secret-key-here
```

### 4. 启动项目

**使用 Docker（推荐）：**

```bash
# Linux/Mac
chmod +x start.sh
./start.sh

# Windows
docker-compose up -d --build
```

**本地开发：**

```bash
# 安装依赖
pip install -r requirements.txt

# 启动 Bot（终端1）
python -m bot.main

# 启动 Web（终端2）
python -m web.app
```

### 5. 访问后台

打开浏览器访问: http://localhost:5000

- 默认用户名: `admin`
- 默认密码: `admin123`（或你在 .env 中设置的密码）

## 使用说明

### 用户端使用

1. 用户在 Telegram 中搜索你的 Bot
2. 点击 "Start" 开始对话
3. 发送任意消息
4. 如果消息不包含过滤关键词，会自动转发给管理员
5. 管理员回复后，Bot 会自动转发给用户

### 管理员端使用

**在 Telegram 中：**

1. 收到用户消息通知
2. 直接回复该消息
3. Bot 自动将回复发送给用户

**在 Web 后台：**

1. **仪表盘** - 查看统计数据
2. **关键词管理** - 添加/删除/启用/禁用过滤关键词
3. **聊天记录** - 查看所有消息历史
4. **拦截记录** - 查看被过滤的广告消息
5. **用户管理** - 拉黑/解除拉黑用户

## 功能特性

### 关键词过滤

- 支持添加无限个过滤关键词
- 可以随时启用/禁用关键词
- 自动统计每个关键词的命中次数
- 过滤不区分大小写

### 消息转发

- 用户消息自动转发给管理员
- 管理员直接回复即可回复用户
- 支持多管理员（消息转发给第一个管理员）
- 保留完整的对话历史

### 用户管理

- 自动记录所有用户信息
- 支持拉黑用户（拉黑后无法发送消息）
- 查看每个用户的消息统计
- 完整的用户活动记录

### Web 后台

- 响应式设计，支持移动端
- 实时统计数据
- 分页显示历史记录
- 简洁美观的 UI

## Docker 命令

```bash
# 查看日志
docker-compose logs -f

# 查看 Bot 日志
docker-compose logs -f tg-bot

# 停止服务
docker-compose down

# 重启服务
docker-compose restart

# 重新构建
docker-compose up -d --build

# 进入容器
docker exec -it tg-contact-bot bash
```

## 常见问题

### 1. Bot 收不到消息？

- 检查 Bot Token 是否正确
- 确保在 Telegram 中向 Bot 发送了 `/start`
- 查看 Docker 日志是否有错误

### 2. 管理员收不到用户消息？

- 检查 ADMIN_IDS 是否配置正确
- 确保管理员向 Bot 发送过 `/start`
- 检查用户消息是否被关键词过滤

### 3. 无法登录 Web 后台？

- 检查 .env 中的 WEB_USERNAME 和 WEB_PASSWORD
- 确保端口 5000 没有被占用
- 清除浏览器 Cookie 重试

### 4. 关键词过滤不生效？

- 检查关键词是否设置为"启用"状态
- 过滤是不区分大小写的
- 查看拦截记录确认是否被拦截

## 生产环境部署建议

### 安全设置

1. **修改默认密码**
   ```env
   WEB_PASSWORD=use-a-strong-password-here
   ```

2. **生成随机密钥**
   ```bash
   python -c "import secrets; print(secrets.token_hex(32))"
   ```

3. **使用 HTTPS**
   - 配置 Nginx 反向代理
   - 使用 Let's Encrypt 免费证书

### 性能优化

1. **数据库优化**
   - 定期清理旧消息记录
   - 考虑使用 PostgreSQL 替代 SQLite

2. **监控告警**
   - 配置 Docker 重启策略
   - 设置日志轮转

### 备份

```bash
# 备份数据库
docker exec tg-contact-bot cp /app/data/bot.db /app/data/bot.db.backup

# 导出到本地
docker cp tg-contact-bot:/app/data/bot.db ./backup/bot.db.$(date +%Y%m%d)
```

## 升级

```bash
# 拉取最新代码
git pull

# 重新构建并启动
docker-compose up -d --build
```

## 技术支持

如有问题，请查看：

1. 项目日志: `docker-compose logs -f`
2. 数据库文件: `./data/bot.db`
3. 配置文件: `.env`

## 开发

### 项目结构

```
tg-contact-bot/
├── bot/                 # Bot 核心代码
│   ├── main.py         # Bot 主程序
│   ├── handlers.py     # 消息处理
│   └── filters.py      # 关键词过滤
├── web/                # Web 后台
│   ├── app.py          # Flask 应用
│   ├── routes.py       # API 路由
│   ├── auth.py         # 用户认证
│   └── templates/      # HTML 模板
├── database/           # 数据库
│   ├── models.py       # 数据模型
│   └── db.py           # 数据库连接
└── config.py           # 配置管理
```

### 扩展功能

可以添加的功能：

- ✨ 支持图片、语音等媒体消息
- ✨ 群组管理功能
- ✨ 自动回复功能
- ✨ 消息模板
- ✨ 多语言支持
- ✨ Webhook 模式（替代轮询）
- ✨ 消息统计分析
- ✨ 导出聊天记录

## License

MIT License
