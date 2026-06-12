# 1Panel 快速导入配置

## 方式一：通过 1Panel 界面（最简单）

### 第 1 步：上传项目
1. 下载本地项目打包：
   - Windows: 压缩 `tg-contact-bot` 文件夹为 `tg-contact-bot.zip`
   
2. 上传到 1Panel：
   - 登录 1Panel → `文件` → `/opt` 目录
   - 点击 `上传`，选择 `tg-contact-bot.zip`
   - 右键解压

### 第 2 步：配置环境
1. 进入项目目录 `/opt/tg-contact-bot`
2. 找到 `.env.example` 文件
3. 复制并重命名为 `.env`
4. 点击编辑，填写配置：

```env
BOT_TOKEN=你的_Bot_Token_从_BotFather_获取
ADMIN_IDS=你的_Telegram_ID_从_userinfobot_获取
WEB_USERNAME=admin
WEB_PASSWORD=设置一个强密码
SECRET_KEY=随便输入一串复杂字符
```

### 第 3 步：创建容器（二选一）

#### 选项 A：使用 Docker Compose（推荐）

1. 1Panel → `容器` → `Compose` → `创建 Compose`
2. 填写：
   - **名称**: `tg-contact-bot`
   - **路径**: 点击选择 `/opt/tg-contact-bot`
3. 点击 `确定` → `构建并启动`

#### 选项 B：使用容器模板

1. 1Panel → `容器` → `容器` → `从模板创建`
2. 复制以下配置：

```yaml
name: tg-contact-bot
image: python:3.11-slim
restart: unless-stopped
ports:
  - "5000:5000"
volumes:
  - /opt/tg-contact-bot:/app
  - /opt/tg-contact-bot/data:/app/data
working_dir: /app
environment:
  - TZ=Asia/Shanghai
command: >
  sh -c "pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple &&
         mkdir -p data &&
         python -m bot.main & python -m web.app"
```

### 第 4 步：验证运行
1. 1Panel → `容器` → 找到 `tg-contact-bot`
2. 点击 `日志` 查看是否正常启动
3. 应该看到：
   ```
   Bot 启动中...
   管理员 ID: [你的ID]
   Web 后台启动: http://0.0.0.0:5000
   ```

### 第 5 步：访问后台
- 浏览器访问: `http://服务器IP:5000`
- 登录账号: `admin` / 你设置的密码

---

## 方式二：通过命令行（高级）

### SSH 连接服务器后执行：

```bash
# 1. 进入目录
cd /opt

# 2. 克隆或上传项目
# 如果有 git：
git clone https://github.com/你的用户名/tg-contact-bot.git
# 或者手动上传并解压

# 3. 进入项目
cd tg-contact-bot

# 4. 配置环境
cp .env.example .env
nano .env  # 编辑配置文件

# 5. 执行快速部署脚本
chmod +x deploy-1panel.sh
./deploy-1panel.sh
```

---

## 开放端口（如果外网无法访问）

### 方法 1：1Panel 防火墙
1. 1Panel → `主机` → `防火墙`
2. 点击 `添加规则`
3. 填写：
   - **端口**: `5000`
   - **协议**: `TCP`
   - **策略**: `允许`
   - **说明**: `TG Bot Web 后台`

### 方法 2：命令行（CentOS/RHEL）
```bash
firewall-cmd --permanent --add-port=5000/tcp
firewall-cmd --reload
```

### 方法 3：命令行（Ubuntu/Debian）
```bash
ufw allow 5000/tcp
ufw reload
```

### 方法 4：服务器商控制台
- 阿里云/腾讯云/华为云等
- 安全组 → 添加规则 → 开放 5000 端口

---

## 配置域名和 HTTPS（推荐）

### 使用 1Panel 反向代理：

1. **添加网站**
   - 1Panel → `网站` → `创建网站`
   - 类型：`反向代理`
   
2. **配置代理**
   - **主域名**: `bot.yourdomain.com`
   - **代理地址**: `http://127.0.0.1:5000`
   - **启用 HTTPS**: ✅ （自动申请 Let's Encrypt 证书）

3. **DNS 解析**
   - 在域名服务商添加 A 记录
   - 主机记录: `bot`
   - 记录值: `服务器IP`

4. **访问**
   - `https://bot.yourdomain.com`

---

## 故障排查

### 1. 容器无法启动
```bash
# 查看日志
docker logs tg-contact-bot

# 常见原因：
# - .env 文件路径错误
# - BOT_TOKEN 格式错误
# - 端口被占用
```

### 2. Bot 没反应
检查清单：
- ✅ BOT_TOKEN 是否正确
- ✅ 是否向 Bot 发送了 /start
- ✅ ADMIN_IDS 是否填对
- ✅ 容器日志是否有错误

### 3. 无法访问后台
```bash
# 检查容器状态
docker ps | grep tg-contact-bot

# 检查端口
netstat -tulpn | grep 5000

# 检查防火墙
firewall-cmd --list-ports
```

### 4. 权限问题
```bash
# 修复目录权限
chmod -R 755 /opt/tg-contact-bot
chown -R root:root /opt/tg-contact-bot
```

---

## 维护操作

### 查看日志
```bash
# 实时查看
docker logs -f tg-contact-bot

# 或在 1Panel
容器 → tg-contact-bot → 日志
```

### 重启服务
```bash
# 命令行
docker restart tg-contact-bot

# 或在 1Panel
容器 → tg-contact-bot → 重启
```

### 备份数据
```bash
# 备份数据库
cp /opt/tg-contact-bot/data/bot.db /opt/backups/bot.db.$(date +%Y%m%d)

# 或在 1Panel
文件 → /opt/tg-contact-bot/data → 下载
```

### 更新项目
```bash
cd /opt/tg-contact-bot
git pull  # 如果用 git
docker-compose down
docker-compose up -d --build
```

---

## 一键复制命令

### 快速部署（复制粘贴）
```bash
cd /opt/tg-contact-bot && \
cp .env.example .env && \
echo "请编辑 .env 文件: nano .env" && \
echo "编辑完成后运行: docker-compose up -d --build"
```

### 查看状态
```bash
docker ps | grep tg-contact-bot && \
docker logs tg-contact-bot --tail 20
```

### 完全清理
```bash
cd /opt/tg-contact-bot && \
docker-compose down && \
rm -rf data/*.db
```

---

## 成功标志

部署成功后，你应该看到：

1. ✅ 容器状态为 `Up`
2. ✅ 日志显示 "Bot 启动中"
3. ✅ 可以访问 `http://IP:5000`
4. ✅ Telegram Bot 可以接收消息
5. ✅ 管理员可以收到消息转发

---

## 需要帮助？

1. 查看日志: `docker logs tg-contact-bot -f`
2. 阅读文档: `1PANEL-DEPLOY.md`（完整版）
3. 检查配置: `cat .env`

祝你部署成功！🎉
