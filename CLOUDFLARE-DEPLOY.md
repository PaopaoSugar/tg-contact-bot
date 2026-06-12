# Cloudflare + 1Panel 完整部署指南

## 📋 前置准备

### 你已有的：
- ✅ Cloudflare 域名：`bot.bbsman.com`
- ✅ 1Panel 服务器

### 需要准备：
- 🔑 Bot Token（从 @BotFather 获取）
- 🆔 Telegram ID（从 @userinfobot 获取）
- 📜 Cloudflare 源证书（下面会教你生成）

---

## 第一步：生成 Cloudflare 源证书

### 1. 登录 Cloudflare

访问：https://dash.cloudflare.com

### 2. 选择你的域名

点击 `bbsman.com`

### 3. 生成源证书

1. 左侧菜单 → `SSL/TLS` → `源服务器`
2. 点击 `创建证书` 按钮

### 4. 配置证书

**证书设置**：
```
主机名：
  *.bbsman.com
  bbsman.com

证书有效期：15 年（推荐）

密钥类型：RSA(2048)（默认）
```

### 5. 下载证书

点击 `创建` 后，会显示两个文本框：

**源证书**（保存为 `cert.pem`）：
```
-----BEGIN CERTIFICATE-----
MIIEpDCCAowC...（很长的一段文本）
-----END CERTIFICATE-----
```

**私钥**（保存为 `key.pem`）：
```
-----BEGIN PRIVATE KEY-----
MIIEvgIBADANB...（很长的一段文本）
-----END PRIVATE KEY-----
```

**⚠️ 重要**：私钥只显示一次，务必保存好！

### 6. 保存证书到本地

在电脑上创建两个文件：

**cert.pem**（复制源证书内容）
**key.pem**（复制私钥内容）

---

## 第二步：配置 Cloudflare DNS

### 1. 回到 Cloudflare 首页

左侧菜单 → `DNS` → `记录`

### 2. 添加 A 记录

点击 `添加记录`：

```
类型：A
名称：bot
IPv4 地址：你的服务器IP
代理状态：✅ 已代理（小云朵图标为橙色）
TTL：自动
```

点击 `保存`

### 3. 配置 SSL/TLS 加密模式

左侧菜单 → `SSL/TLS` → `概述`

选择加密模式：**完全（严格）**

```
关闭 → 灵活 → 完全 → 完全(严格) ← 选这个
```

---

## 第三步：上传项目到 1Panel

### 1. 打包项目（在本地执行）

```bash
# Windows
cd D:\cc\tg-contact-bot
tar -czf tg-contact-bot.tar.gz .

# 或者右键压缩为 ZIP
```

### 2. 上传到 1Panel

1. 打开 1Panel：`http://你的服务器IP:端口`
2. 左侧菜单 → `文件`
3. 进入 `/opt` 目录
4. 点击 `上传` 按钮
5. 选择 `tg-contact-bot.tar.gz` 或 `.zip` 文件
6. 上传完成后，右键文件 → `解压`

### 3. 创建项目目录

```bash
# 或者通过 SSH 执行
mkdir -p /opt/tg-contact-bot
cd /opt/tg-contact-bot
```

---

## 第四步：配置项目

### 1. 创建 .env 文件

1Panel 文件管理 → 进入 `/opt/tg-contact-bot`
点击 `新建文件` → 文件名：`.env`

**填入以下内容**：
```env
# Telegram Bot 配置
BOT_TOKEN=你的_Bot_Token_从_BotFather_获取
ADMIN_IDS=你的_Telegram_ID

# Web 后台配置
WEB_USERNAME=admin
WEB_PASSWORD=设置一个强密码

# 密钥（随机生成）
SECRET_KEY=随便输入一串复杂字符串如aB3$xY9@zK7mN

# 数据库
DATABASE_URL=sqlite:///data/bot.db

# 服务配置
WEB_HOST=0.0.0.0
WEB_PORT=5000
```

**⚠️ 重要**：
- `BOT_TOKEN`：从 @BotFather 获取（格式：`123456:ABC-DEF...`）
- `ADMIN_IDS`：从 @userinfobot 获取（格式：`123456789`）

保存文件。

---

## 第五步：创建 Docker Compose

### 1. 进入容器页面

1Panel → 左侧菜单 → `容器` → `Compose`

### 2. 创建 Compose 项目

点击 `创建 Compose`

**填写信息**：
```
名称：tg-contact-bot
路径：选择 /opt/tg-contact-bot
```

### 3. 启动容器

点击 `确定`

1Panel 会自动读取 `docker-compose.yml` 并启动容器

### 4. 查看日志

在 Compose 列表中，找到 `tg-contact-bot`
点击 `日志` 图标，查看启动日志

**正常日志应该显示**：
```
安装依赖...
Bot 启动中...
管理员 ID: [你的ID]
Web 启动中...
Web 后台启动: http://0.0.0.0:5000
```

---

## 第六步：上传证书到 1Panel

### 1. 创建证书目录

1Panel 文件管理 → `/opt/tg-contact-bot`
新建文件夹 → `certs`

### 2. 上传证书文件

进入 `certs` 目录，上传两个文件：
- `cert.pem`（Cloudflare 源证书）
- `key.pem`（私钥）

**或者通过 SSH**：
```bash
cd /opt/tg-contact-bot
mkdir -p certs

# 创建证书文件
nano certs/cert.pem
# 粘贴 Cloudflare 源证书内容，Ctrl+X 保存

nano certs/key.pem
# 粘贴私钥内容，Ctrl+X 保存

# 设置权限
chmod 600 certs/key.pem
chmod 644 certs/cert.pem
```

---

## 第七步：配置 Nginx 反向代理

### 1. 创建网站

1Panel → 左侧菜单 → `网站` → `创建网站`

### 2. 选择类型

选择：`反向代理`

### 3. 填写配置

**基本信息**：
```
主域名：bot.bbsman.com
协议：HTTP（先用 HTTP，稍后配置 SSL）
代理地址：http://127.0.0.1:5000
```

点击 `确定`

### 4. 配置 SSL 证书

在网站列表中，找到 `bot.bbsman.com`

点击 `配置` → `HTTPS` → `其他证书`

**上传证书**：
```
证书文件：选择 /opt/tg-contact-bot/certs/cert.pem
密钥文件：选择 /opt/tg-contact-bot/certs/key.pem
```

点击 `保存`

### 5. 启用 HTTPS

勾选：
- ✅ 启用 HTTPS
- ✅ HTTP 重定向到 HTTPS（自动跳转）
- ✅ HSTS（可选，增强安全）

点击 `保存`

### 6. 配置代理参数（重要）

点击 `配置` → `反向代理`

在配置文件中添加以下内容（如果没有的话）：

```nginx
location / {
    proxy_pass http://127.0.0.1:5000;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_set_header X-Forwarded-Host $host;
    
    # WebSocket 支持（如果需要）
    proxy_http_version 1.1;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection "upgrade";
    
    # 超时设置
    proxy_connect_timeout 60s;
    proxy_send_timeout 60s;
    proxy_read_timeout 60s;
}
```

点击 `保存`

---

## 第八步：开放防火墙端口

### 1. 在 1Panel 开放端口

1Panel → 左侧菜单 → `主机` → `防火墙`

添加以下规则：
```
端口：80    协议：TCP    策略：允许    说明：HTTP
端口：443   协议：TCP    策略：允许    说明：HTTPS
```

### 2. 在服务器商控制台开放（如果有）

如果是阿里云/腾讯云等：
- 登录控制台
- 找到安全组规则
- 添加：80、443 端口

---

## 第九步：测试访问

### 1. 测试 HTTPS 访问

浏览器打开：`https://bot.bbsman.com`

**应该看到**：
- 登录页面
- 地址栏有 🔒 图标
- 证书有效

### 2. 登录后台

```
用户名：admin
密码：你在 .env 中设置的密码
```

### 3. 测试 Telegram Bot

1. Telegram 搜索你的 Bot
2. 发送 `/start`
3. 发送测试消息："你好"
4. 检查管理员是否收到消息
5. 管理员回复消息
6. 检查用户是否收到回复

---

## 第十步：添加关键词（可选）

### 1. 登录 Web 后台

`https://bot.bbsman.com`

### 2. 进入关键词管理

左侧菜单 → `关键词管理`

### 3. 添加关键词

点击 `添加关键词` 按钮

**推荐关键词**：
```
广告
加群
微信
推广
兼职
代理
```

### 4. 测试过滤

让用户发送包含关键词的消息，检查是否被拦截

---

## 验证清单 ✅

### DNS 验证
```bash
# 检查 DNS 解析
nslookup bot.bbsman.com

# 应该返回你的服务器 IP
```

### SSL 证书验证
```bash
# 测试 HTTPS 连接
curl -I https://bot.bbsman.com

# 应该返回 200 OK
```

### 服务验证
```bash
# 检查容器状态
docker ps | grep tg-contact-bot

# 应该显示 Up X minutes

# 查看日志
docker logs tg-contact-bot --tail 50
```

### Cloudflare 验证

访问：https://bot.bbsman.com

1. 浏览器地址栏 → 点击 🔒 图标
2. 查看证书
3. 确认：
   - 颁发者：Cloudflare
   - 主题：*.bbsman.com
   - 有效期正常

---

## 常见问题排查

### 问题 1: 502 Bad Gateway

**原因**：Docker 容器未启动或端口未监听

**解决**：
```bash
# 1. 检查容器状态
docker ps | grep tg-contact-bot

# 2. 如果没有运行，启动容器
cd /opt/tg-contact-bot
docker-compose up -d

# 3. 查看日志
docker logs tg-contact-bot -f

# 4. 检查端口
netstat -tulpn | grep 5000
```

---

### 问题 2: SSL 证书错误

**原因**：证书文件格式错误或路径不对

**解决**：
```bash
# 1. 检查证书文件
ls -la /opt/tg-contact-bot/certs/

# 2. 验证证书格式
openssl x509 -in /opt/tg-contact-bot/certs/cert.pem -text -noout

# 3. 验证私钥格式
openssl rsa -in /opt/tg-contact-bot/certs/key.pem -check

# 4. 重新上传证书（确保复制完整）
```

---

### 问题 3: Cloudflare 显示 "太多重定向"

**原因**：SSL 模式配置错误

**解决**：

Cloudflare → `SSL/TLS` → `概述`

确保选择：**完全（严格）**

---

### 问题 4: Bot 无响应

**原因**：BOT_TOKEN 或 ADMIN_IDS 配置错误

**解决**：
```bash
# 1. 检查配置
cat /opt/tg-contact-bot/.env

# 2. 确认 BOT_TOKEN 正确（从 @BotFather 重新获取）
# 3. 确认 ADMIN_IDS 正确（从 @userinfobot 获取）

# 4. 重启容器
docker-compose restart
```

---

### 问题 5: 无法访问 Web 后台

**检查步骤**：

```bash
# 1. 容器是否运行
docker ps | grep tg-contact-bot

# 2. 端口是否监听
netstat -tulpn | grep 5000

# 3. Nginx 配置是否正确
nginx -t

# 4. 防火墙是否开放
firewall-cmd --list-ports

# 5. Cloudflare DNS 是否生效
ping bot.bbsman.com
```

---

## 完整配置示例

### Nginx 配置（参考）

位置：1Panel → 网站 → bot.bbsman.com → 配置

```nginx
server {
    listen 80;
    listen 443 ssl http2;
    server_name bot.bbsman.com;
    
    # SSL 证书
    ssl_certificate /opt/tg-contact-bot/certs/cert.pem;
    ssl_certificate_key /opt/tg-contact-bot/certs/key.pem;
    
    # SSL 配置
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers ECDHE-RSA-AES128-GCM-SHA256:HIGH:!aNULL:!MD5:!RC4:!DHE;
    ssl_prefer_server_ciphers on;
    ssl_session_cache shared:SSL:10m;
    ssl_session_timeout 10m;
    
    # HTTP 重定向到 HTTPS
    if ($scheme = http) {
        return 301 https://$server_name$request_uri;
    }
    
    # 日志
    access_log /var/log/nginx/bot.bbsman.com.access.log;
    error_log /var/log/nginx/bot.bbsman.com.error.log;
    
    # 反向代理
    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }
}
```

---

## 维护建议

### 1. 定期备份

```bash
# 添加定时任务
crontab -e

# 每天凌晨 3 点备份
0 3 * * * /opt/tg-contact-bot/db-manager.sh backup
```

### 2. 监控服务

```bash
# 每小时检查一次
0 * * * * /opt/tg-contact-bot/monitor.sh auto
```

### 3. 证书续期

Cloudflare 源证书有效期 15 年，到期前重新生成即可。

---

## 成功标志 🎉

部署成功后，你应该：

1. ✅ 可以通过 `https://bot.bbsman.com` 访问
2. ✅ 浏览器地址栏显示 🔒 图标
3. ✅ 能正常登录 Web 后台
4. ✅ Telegram Bot 可以接收和回复消息
5. ✅ 关键词过滤功能正常

---

## 快速命令参考

```bash
# 查看容器日志
docker logs tg-contact-bot -f

# 重启容器
cd /opt/tg-contact-bot && docker-compose restart

# 停止容器
docker-compose down

# 启动容器
docker-compose up -d

# 进入容器
docker exec -it tg-contact-bot bash

# 查看 Nginx 配置
nginx -t

# 重载 Nginx
nginx -s reload

# 查看监听端口
netstat -tulpn | grep -E '80|443|5000'

# 检查证书
openssl s_client -connect bot.bbsman.com:443 -servername bot.bbsman.com
```

---

<div align="center">

## 🎊 部署完成！

**现在访问**: https://bot.bbsman.com

**有问题？查看**:
- MAINTENANCE.md - 维护指南
- QUICKSTART.md - 故障排查
- 或运行：`./monitor.sh check`

祝你使用愉快！🚀

</div>
