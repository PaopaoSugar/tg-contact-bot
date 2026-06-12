# 1Panel Docker 部署指南

## 方法一：使用 Docker Compose（推荐）

### 步骤 1：上传项目文件

1. **打包项目**（在本地执行）
```bash
cd D:\cc\tg-contact-bot
tar -czf tg-contact-bot.tar.gz .
```

2. **上传到服务器**
- 打开 1Panel 面板
- 进入 `文件` → `根目录` 或选择其他目录（如 `/opt`）
- 点击 `上传` 按钮，上传 `tg-contact-bot.tar.gz`

3. **解压文件**
- 在 1Panel 文件管理中，选中 `tg-contact-bot.tar.gz`
- 点击 `解压` 按钮
- 或使用终端：
```bash
cd /opt
mkdir tg-contact-bot
tar -xzf tg-contact-bot.tar.gz -C tg-contact-bot
cd tg-contact-bot
```

### 步骤 2：配置环境变量

1. **创建 .env 文件**
- 在 1Panel 文件管理中，进入项目目录
- 点击 `新建文件`，文件名：`.env`
- 或使用终端：
```bash
cd /opt/tg-contact-bot
cp .env.example .env
nano .env  # 或 vi .env
```

2. **编辑配置**
```env
# Telegram Bot 配置
BOT_TOKEN=你的Bot_Token
ADMIN_IDS=你的Telegram_ID

# Web 后台配置
WEB_USERNAME=admin
WEB_PASSWORD=修改为强密码

# 密钥（必须修改）
SECRET_KEY=生成一个随机字符串

# 数据库
DATABASE_URL=sqlite:///data/bot.db

# 服务配置
WEB_HOST=0.0.0.0
WEB_PORT=5000
```

### 步骤 3：使用 1Panel 创建 Docker Compose

1. **进入容器页面**
   - 1Panel 左侧菜单 → `容器` → `Compose`

2. **创建 Compose 项目**
   - 点击 `创建 Compose`
   - 填写信息：
     - **名称**：`tg-contact-bot`
     - **工作目录**：选择 `/opt/tg-contact-bot`（你上传项目的目录）
     - **Compose 文件路径**：`docker-compose.yml`

3. **验证配置**
   - 1Panel 会自动读取 `docker-compose.yml`
   - 检查配置是否正确

4. **启动容器**
   - 点击 `创建并启动`

### 步骤 4：配置端口映射（可选）

如果需要外部访问 Web 后台：

1. **使用 Nginx 反向代理**（1Panel 自带）
   - 左侧菜单 → `网站`
   - 点击 `创建网站` → `反向代理`
   - 配置：
     - **域名**：`bot.yourdomain.com`
     - **代理地址**：`http://127.0.0.1:5000`
     - **启用 HTTPS**：推荐

2. **或直接开放端口**
   - 在服务器防火墙开放 5000 端口
   - 1Panel → `主机` → `防火墙` → 添加规则

### 步骤 5：查看和管理

1. **查看日志**
   - 1Panel → `容器` → `Compose`
   - 找到 `tg-contact-bot` 项目
   - 点击 `日志` 图标

2. **管理容器**
   - 停止：点击 `停止` 按钮
   - 重启：点击 `重启` 按钮
   - 删除：点击 `删除` 按钮

3. **访问后台**
   - 浏览器访问：`http://服务器IP:5000`
   - 或：`https://bot.yourdomain.com`（如果配置了域名）

---

## 方法二：使用 1Panel 界面创建容器

如果不想用 Docker Compose，可以手动创建：

### 步骤 1：构建镜像

1. **上传项目文件**（同方法一）

2. **进入终端**
   - 1Panel → `主机` → `终端`

3. **构建镜像**
```bash
cd /opt/tg-contact-bot
docker build -t tg-contact-bot:latest .
```

### 步骤 2：创建容器

1. **进入容器页面**
   - 1Panel → `容器` → `容器`

2. **创建容器**
   - 点击 `创建容器`
   - 填写配置：

**基础配置：**
```
容器名称：tg-contact-bot
镜像：tg-contact-bot:latest
重启策略：unless-stopped
```

**端口映射：**
```
容器端口：5000  →  主机端口：5000
```

**目录挂载：**
```
主机目录：/opt/tg-contact-bot/data  →  容器目录：/app/data
主机目录：/opt/tg-contact-bot/.env  →  容器目录：/app/.env
```

**环境变量：**（或者使用挂载 .env 文件）
```
BOT_TOKEN=你的Token
ADMIN_IDS=你的ID
WEB_USERNAME=admin
WEB_PASSWORD=你的密码
SECRET_KEY=随机字符串
TZ=Asia/Shanghai
```

3. **启动容器**
   - 点击 `创建并启动`

---

## 详细操作截图参考

### 1. 上传文件
```
1Panel → 文件 → /opt → 上传
```

### 2. 创建 Compose
```
1Panel → 容器 → Compose → 创建 Compose
名称：tg-contact-bot
工作目录：/opt/tg-contact-bot
文件：docker-compose.yml
```

### 3. 查看日志
```
1Panel → 容器 → Compose → tg-contact-bot → 日志
```

### 4. 配置反向代理
```
1Panel → 网站 → 创建网站 → 反向代理
主域名：bot.yourdomain.com
代理地址：http://127.0.0.1:5000
```

---

## 验证部署

### 1. 检查容器状态
```bash
# 在 1Panel 终端执行
docker ps | grep tg-contact-bot
```

应该看到：
```
CONTAINER ID   IMAGE              STATUS         PORTS
xxxxx          tg-contact-bot     Up 5 minutes   0.0.0.0:5000->5000/tcp
```

### 2. 检查日志
```bash
docker logs tg-contact-bot
```

应该看到：
```
Bot 启动中...
管理员 ID: [你的ID]
Web 后台启动: http://0.0.0.0:5000
```

### 3. 测试访问

**本地测试：**
```bash
curl http://localhost:5000
```

**远程测试：**
浏览器访问 `http://服务器IP:5000`

### 4. 测试 Bot

1. Telegram 搜索你的 Bot
2. 发送 `/start`
3. 发送测试消息
4. 检查是否收到转发

---

## 常见问题

### 1. 端口 5000 被占用
```bash
# 查看端口占用
netstat -tulpn | grep 5000

# 修改端口
# 编辑 docker-compose.yml
ports:
  - "8080:5000"  # 改为 8080
```

### 2. 容器无法启动
```bash
# 查看详细日志
docker logs tg-contact-bot -f

# 常见原因：
# - .env 文件不存在
# - BOT_TOKEN 错误
# - 端口被占用
```

### 3. 无法访问后台
```bash
# 检查防火墙
firewall-cmd --list-ports

# 开放端口
firewall-cmd --permanent --add-port=5000/tcp
firewall-cmd --reload
```

### 4. Bot 没反应
```bash
# 检查 Bot 进程
docker exec tg-contact-bot ps aux | grep python

# 重启容器
docker restart tg-contact-bot
```

---

## 生产环境优化

### 1. 使用域名 + HTTPS

在 1Panel 配置：
```
网站 → 创建网站 → 反向代理
域名：bot.yourdomain.com
代理地址：http://127.0.0.1:5000
SSL：Let's Encrypt（自动申请证书）
```

### 2. 配置自动备份

```bash
# 创建备份脚本
cat > /opt/backup-bot.sh << 'EOF'
#!/bin/bash
DATE=$(date +%Y%m%d_%H%M%S)
tar -czf /opt/backups/tg-bot-$DATE.tar.gz /opt/tg-contact-bot/data/
# 保留最近 7 天的备份
find /opt/backups/ -name "tg-bot-*.tar.gz" -mtime +7 -delete
EOF

chmod +x /opt/backup-bot.sh

# 添加定时任务（每天凌晨 2 点）
# 1Panel → 计划任务 → 添加任务
# 类型：Shell 脚本
# 执行周期：0 2 * * *
# 脚本内容：/opt/backup-bot.sh
```

### 3. 监控告警

```bash
# 在 1Panel 添加监控
# 主机 → 监控 → 添加监控项
# 监控 Docker 容器状态
```

---

## 更新项目

### 方法 1：1Panel 界面操作
1. 上传新的项目文件
2. 停止容器：`容器 → Compose → tg-contact-bot → 停止`
3. 解压覆盖旧文件
4. 重新构建：`重新构建并启动`

### 方法 2：命令行操作
```bash
# 1Panel 终端执行
cd /opt/tg-contact-bot

# 备份数据
cp -r data data.backup

# 拉取新代码（如果用 git）
git pull

# 重新构建
docker-compose down
docker-compose up -d --build
```

---

## 快速命令参考

```bash
# 查看容器状态
docker ps

# 查看日志
docker logs tg-contact-bot -f

# 重启容器
docker restart tg-contact-bot

# 停止容器
docker stop tg-contact-bot

# 进入容器
docker exec -it tg-contact-bot bash

# 查看数据库
docker exec -it tg-contact-bot sqlite3 /app/data/bot.db

# 备份数据库
docker cp tg-contact-bot:/app/data/bot.db ./bot.db.backup
```

---

## 总结

**推荐流程：**

1. ✅ 本地打包项目 → 上传到 1Panel
2. ✅ 配置 .env 文件
3. ✅ 使用 Docker Compose 创建（最简单）
4. ✅ 配置反向代理（域名 + HTTPS）
5. ✅ 测试功能
6. ✅ 配置自动备份

**访问地址：**
- 直接访问：`http://服务器IP:5000`
- 域名访问：`https://bot.yourdomain.com`

🎉 **部署完成！**
