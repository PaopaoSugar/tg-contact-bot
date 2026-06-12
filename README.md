# TG Contact Bot - Telegram 双向联系机器人

<div align="center">

**一个功能完善的 Telegram 客服机器人，支持双向消息转发、智能过滤和 Web 后台管理**

[![Python](https://img.shields.io/badge/Python-3.11-blue.svg)](https://www.python.org/)
[![Docker](https://img.shields.io/badge/Docker-Ready-brightgreen.svg)](https://www.docker.com/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

</div>

---

## ✨ 功能特性

| 功能 | 描述 |
|------|------|
| 💬 **双向联系** | 用户通过 Bot 联系管理员，管理员可直接回复 |
| 🛡️ **智能过滤** | 关键词黑名单，自动拦截广告和垃圾消息 |
| 🌐 **Web 后台** | 现代化管理界面，支持移动端访问 |
| 📝 **历史记录** | 完整的聊天记录和拦截记录 |
| 👥 **用户管理** | 查看用户列表，支持拉黑功能 |
| ⚡ **高性能** | 基于 aiogram 3.x 异步处理 |
| 🐳 **Docker 部署** | 一键启动，开箱即用 |

## 🎯 使用场景

- 📞 **客户咨询** - 用户通过 Telegram Bot 向你咨询问题
- 🛒 **订单查询** - 客户发送订单号查询状态
- 💼 **商务合作** - 筛选掉广告，只接收真实商务咨询
- 🎓 **技术支持** - 提供在线技术支持服务
- 📣 **活动报名** - 收集用户报名信息

## 🚀 快速开始

### 📋 前置准备

1. **获取 Bot Token**
   - Telegram 搜索 `@BotFather`
   - 发送 `/newbot` 创建机器人
   - 保存 Token

2. **获取 Telegram ID**
   - Telegram 搜索 `@userinfobot`
   - 发送任意消息获取你的 ID

### ⚙️ 配置部署

#### 方法 1: Docker Compose（推荐）

```bash
# 1. 克隆项目
git clone https://github.com/PaopaoSugar/tg-contact-bot.git
cd tg-contact-bot

# 2. 配置环境
cp .env.example .env

BOT_TOKEN=Bot Token
ADMIN_IDS=Telegram ID
WEB_USERNAME=登录账户
WEB_PASSWORD=登录密码
SECRET_KEY=随意，复杂点更好
DATABASE_URL=sqlite:///data/bot.db
WEB_HOST=0.0.0.0
WEB_PORT=5000

nano .env

# 3. 启动服务
docker-compose up -d

# 4. 访问后台
# 浏览器打开: http://localhost:5000
```

#### 方法 2: 1Panel 部署

详见：[1PANEL-QUICK.md](1PANEL-QUICK.md)

### 🎮 详细教程

- **快速开始**: 查看 [QUICKSTART.md](QUICKSTART.md)
- **1Panel 部署**: 查看 [1PANEL-QUICK.md](1PANEL-QUICK.md)
- **Cloudflare HTTPS**: 查看 [CLOUDFLARE-DEPLOY.md](CLOUDFLARE-DEPLOY.md)
- **完整文档**: 查看 [INDEX.md](INDEX.md)

## 📂 项目结构

```
tg-contact-bot/
├── bot/                      # Telegram Bot 核心
│   ├── main.py              # Bot 主程序
│   ├── handlers.py          # 消息处理器
│   └── filters.py           # 关键词过滤
├── web/                      # Web 后台
│   ├── app.py               # Flask 应用
│   ├── routes.py            # API 路由
│   ├── auth.py              # 用户认证
│   └── templates/           # 前端模板（5个页面）
│       ├── login.html       # 登录页
│       ├── keywords.html    # 关键词管理
│       ├── messages.html    # 聊天记录
│       ├── filtered.html    # 拦截记录
│       └── users.html       # 用户管理
├── database/                 # 数据库层
│   ├── models.py            # 数据模型
│   └── db.py                # 数据库连接
├── config.py                # 配置管理
├── requirements.txt         # Python 依赖
├── Dockerfile               # Docker 镜像
├── docker-compose.yml       # Docker 编排
└── .env.example             # 配置模板
```

## ⚙️ 配置说明

在 `.env` 文件中配置以下参数：

| 参数 | 说明 | 示例 |
|------|------|------|
| `BOT_TOKEN` | Telegram Bot Token（必填） | `123456:ABC-DEF...` |
| `ADMIN_IDS` | 管理员 ID，多个用逗号分隔（必填） | `123456789` |
| `WEB_USERNAME` | 后台登录用户名 | `admin` |
| `WEB_PASSWORD` | 后台登录密码 | `your_password` |
| `SECRET_KEY` | Flask 会话密钥 | `随机字符串` |
| `DATABASE_URL` | 数据库路径 | `sqlite:///data/bot.db` |
| `WEB_HOST` | Web 监听地址 | `0.0.0.0` |
| `WEB_PORT` | Web 监听端口 | `5000` |

## 📖 使用流程

### 👤 用户端使用

1. **开始对话**
   - 在 Telegram 搜索你的 Bot
   - 点击 `Start` 或发送 `/start`

2. **发送消息**
   - 直接发送文字消息
   - 系统自动进行关键词检测

3. **接收回复**
   - 管理员回复后自动收到消息

### 👨‍💼 管理员使用

**在 Telegram 中：**
1. 收到用户消息通知（包含用户信息）
2. 直接回复该消息
3. Bot 自动转发给用户

**在 Web 后台：**
1. 登录后台：`https://your-domain.com`
2. 关键词管理：添加过滤关键词
3. 聊天记录：查看所有对话
4. 拦截记录：查看被过滤的消息
5. 用户管理：拉黑骚扰用户

## 🌐 Web 后台功能

### 1. 关键词管理
- 添加/删除/启用/禁用过滤关键词
- 查看关键词命中次数
- 批量导入关键词

### 2. 聊天记录
- 查看所有用户消息
- 分页显示，支持筛选
- 显示用户信息和时间

### 3. 拦截记录
- 查看被过滤的消息
- 显示触发的关键词
- 支持筛选和搜索

### 4. 用户管理
- 查看所有用户列表
- 显示用户消息数量
- 拉黑/解除拉黑用户

## 🏗️ 技术栈

**后端**
- Python 3.11
- aiogram 3.x（Telegram Bot 框架）
- Flask（Web 框架）
- SQLAlchemy + SQLite（数据库）

**前端**
- Bootstrap 5（UI 框架）
- Axios（HTTP 客户端）
- 响应式设计

**部署**
- Docker + Docker Compose
- 支持 1Panel 一键部署
- 支持 Cloudflare 源证书

## 🔧 维护工具

项目提供多个维护脚本：

| 脚本 | 功能 |
|------|------|
| `monitor.sh` | 监控和自动维护 |
| `db-manager.sh` | 数据库管理 |
| `import-keywords.sh` | 批量导入关键词 |
| `deploy-1panel.sh` | 1Panel 部署 |

详见：[MAINTENANCE.md](MAINTENANCE.md)

## 📊 API 接口

完整的 RESTful API 接口：

- `GET /api/keywords` - 获取关键词列表
- `POST /api/keywords` - 添加关键词
- `PUT /api/keywords/<id>` - 更新关键词
- `DELETE /api/keywords/<id>` - 删除关键词
- `GET /api/messages` - 获取消息列表
- `GET /api/users` - 获取用户列表
- `POST /api/users/<id>/block` - 拉黑/解除拉黑

详见：[API.md](API.md)

## 🔧 常用命令

```bash
# 查看日志
docker-compose logs -f

# 重启服务
docker-compose restart

# 停止服务
docker-compose down

# 进入容器
docker exec -it tg-contact-bot bash

# 备份数据
docker cp tg-contact-bot:/app/data/bot.db ./backup/
```

## ❓ 常见问题

<details>
<summary><b>Bot 收不到消息？</b></summary>

- 检查 `BOT_TOKEN` 是否正确
- 确保向 Bot 发送了 `/start`
- 查看容器日志是否有错误
</details>

<details>
<summary><b>管理员收不到转发？</b></summary>

- 检查 `ADMIN_IDS` 是否正确
- 确保管理员向 Bot 发送过 `/start`
- 检查消息是否被关键词过滤
</details>

<details>
<summary><b>无法访问 Web 后台？</b></summary>

- 检查端口 5000 是否开放
- 检查防火墙规则
- 确认 Docker 容器正在运行
</details>

<details>
<summary><b>如何修改端口？</b></summary>

编辑 `docker-compose.yml`:
```yaml
ports:
  - "8080:5000"  # 改为其他端口
```
</details>

## 🔐 安全建议

1. **修改默认密码**
   ```env
   WEB_PASSWORD=使用强密码
   ```

2. **生成随机密钥**
   ```bash
   python -c "import secrets; print(secrets.token_hex(32))"
   ```

3. **使用 HTTPS**
   - 配置 Nginx 反向代理
   - 使用 Cloudflare 源证书

4. **定期备份**
   ```bash
   cp data/bot.db backups/bot.db.$(date +%Y%m%d)
   ```

## 📄 开源协议

本项目采用 [MIT License](LICENSE) 开源协议

## 🤝 贡献指南

欢迎贡献代码！请遵循以下步骤：

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 提交 Pull Request

**贡献内容**：
- 🐛 Bug 修复
- ✨ 新功能
- 📝 文档改进
- 🎨 UI/UX 优化
- 🌍 多语言支持

## 📧 问题反馈

遇到问题或有建议？

1. 💬 提交 [GitHub Issue](https://github.com/YOUR_USERNAME/tg-contact-bot/issues)
2. 📖 查看 [完整文档](INDEX.md)
3. 💡 查看 [常见问题](#-常见问题)

## 🌟 Star History

如果这个项目对你有帮助，请给一个 ⭐ Star！

## 📊 统计

![GitHub stars](https://img.shields.io/github/stars/YOUR_USERNAME/tg-contact-bot?style=social)
![GitHub forks](https://img.shields.io/github/forks/YOUR_USERNAME/tg-contact-bot?style=social)
![GitHub issues](https://img.shields.io/github/issues/YOUR_USERNAME/tg-contact-bot)

---

<div align="center">

**⭐ 如果觉得不错，请给个 Star 支持一下！⭐**

Made with ❤️ by Open Source Community

</div>
