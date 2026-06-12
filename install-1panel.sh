#!/bin/bash

# TG Contact Bot - 一键部署到 1Panel
# 适用于：已经安装 1Panel 的服务器

echo "======================================"
echo "TG Contact Bot - 1Panel 一键部署"
echo "======================================"
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查是否为 root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}❌ 请使用 root 权限运行此脚本${NC}"
    echo "使用: sudo ./install-1panel.sh"
    exit 1
fi

# 步骤 1: 选择安装目录
echo -e "${YELLOW}📁 选择安装目录${NC}"
echo "推荐目录："
echo "  1) /opt/tg-contact-bot (推荐)"
echo "  2) /www/wwwroot/tg-contact-bot"
echo "  3) 自定义路径"
echo ""
read -p "请选择 [1-3]: " dir_choice

case $dir_choice in
    1)
        INSTALL_DIR="/opt/tg-contact-bot"
        ;;
    2)
        INSTALL_DIR="/www/wwwroot/tg-contact-bot"
        ;;
    3)
        read -p "输入自定义路径: " custom_dir
        INSTALL_DIR="$custom_dir"
        ;;
    *)
        echo -e "${RED}❌ 无效选择，使用默认路径${NC}"
        INSTALL_DIR="/opt/tg-contact-bot"
        ;;
esac

echo -e "${GREEN}✅ 安装目录: $INSTALL_DIR${NC}"
echo ""

# 步骤 2: 创建目录
echo -e "${YELLOW}📂 创建项目目录...${NC}"
mkdir -p "$INSTALL_DIR"
cd "$INSTALL_DIR" || exit 1

# 步骤 3: 检查是否已有项目文件
if [ -f "docker-compose.yml" ]; then
    echo -e "${YELLOW}⚠️  检测到已存在的项目${NC}"
    read -p "是否覆盖？(y/n): " overwrite
    if [ "$overwrite" != "y" ]; then
        echo "取消安装"
        exit 0
    fi
fi

# 步骤 4: 获取配置
echo ""
echo -e "${YELLOW}⚙️  配置 Bot 信息${NC}"
echo ""

# Bot Token
while true; do
    read -p "请输入 Bot Token (从 @BotFather 获取): " bot_token
    if [ -z "$bot_token" ]; then
        echo -e "${RED}❌ Bot Token 不能为空${NC}"
    else
        break
    fi
done

# Admin ID
while true; do
    read -p "请输入管理员 Telegram ID (从 @userinfobot 获取): " admin_id
    if [ -z "$admin_id" ]; then
        echo -e "${RED}❌ 管理员 ID 不能为空${NC}"
    else
        break
    fi
done

# Web 用户名
read -p "Web 后台用户名 [默认: admin]: " web_user
web_user=${web_user:-admin}

# Web 密码
while true; do
    read -sp "Web 后台密码 (至少 6 位): " web_pass
    echo ""
    if [ ${#web_pass} -lt 6 ]; then
        echo -e "${RED}❌ 密码至少 6 位${NC}"
    else
        break
    fi
done

# 生成随机密钥
secret_key=$(openssl rand -hex 32)

# Web 端口
read -p "Web 后台端口 [默认: 5000]: " web_port
web_port=${web_port:-5000}

echo ""
echo -e "${GREEN}✅ 配置信息确认${NC}"
echo "Bot Token: ${bot_token:0:15}..."
echo "管理员 ID: $admin_id"
echo "Web 用户名: $web_user"
echo "Web 端口: $web_port"
echo ""
read -p "确认无误？(y/n): " confirm
if [ "$confirm" != "y" ]; then
    echo "取消安装"
    exit 0
fi

# 步骤 5: 创建 .env 文件
echo ""
echo -e "${YELLOW}📝 创建配置文件...${NC}"
cat > .env << EOF
# Telegram Bot 配置
BOT_TOKEN=$bot_token
ADMIN_IDS=$admin_id

# Web 后台配置
WEB_USERNAME=$web_user
WEB_PASSWORD=$web_pass
SECRET_KEY=$secret_key

# 数据库配置
DATABASE_URL=sqlite:///data/bot.db

# 服务配置
WEB_HOST=0.0.0.0
WEB_PORT=5000
EOF

echo -e "${GREEN}✅ 配置文件创建完成${NC}"

# 步骤 6: 创建 docker-compose.yml
echo -e "${YELLOW}📝 创建 Docker 配置...${NC}"
cat > docker-compose.yml << 'EOF'
version: '3.8'

services:
  tg-bot:
    image: python:3.11-slim
    container_name: tg-contact-bot
    restart: unless-stopped
    ports:
      - "${WEB_PORT:-5000}:5000"
    volumes:
      - ./:/app
      - ./data:/app/data
    working_dir: /app
    environment:
      - TZ=Asia/Shanghai
    command: >
      sh -c "
      echo '安装依赖...' &&
      pip install --no-cache-dir -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple &&
      echo 'Bot 启动中...' &&
      python -m bot.main &
      echo 'Web 启动中...' &&
      python -m web.app
      "
    networks:
      - bot-network

networks:
  bot-network:
    driver: bridge
EOF

# 创建 requirements.txt
cat > requirements.txt << 'EOF'
aiogram==3.13.1
aiohttp==3.10.5
Flask==3.0.3
Flask-Login==0.6.3
Flask-CORS==4.0.1
SQLAlchemy==2.0.35
aiosqlite==0.20.0
python-dotenv==1.0.1
python-dateutil==2.9.0
werkzeug==3.0.4
EOF

echo -e "${GREEN}✅ Docker 配置创建完成${NC}"

# 步骤 7: 创建项目文件（简化版，仅核心文件）
echo -e "${YELLOW}📦 准备项目文件...${NC}"
echo -e "${YELLOW}⚠️  注意：需要上传完整项目文件到此目录${NC}"
echo ""
echo "请执行以下操作之一："
echo "1. 从本地上传完整的 tg-contact-bot 项目"
echo "2. 使用 git clone 克隆项目"
echo "3. 手动复制所有 .py 文件和 templates/ 目录"
echo ""
read -p "是否已准备好项目文件？(y/n): " files_ready

if [ "$files_ready" != "y" ]; then
    echo ""
    echo -e "${YELLOW}📋 上传指南：${NC}"
    echo "方式 1 - SCP 上传："
    echo "  scp -r tg-contact-bot/* root@服务器IP:$INSTALL_DIR/"
    echo ""
    echo "方式 2 - 1Panel 文件管理："
    echo "  1. 打包项目: tar -czf tg-bot.tar.gz tg-contact-bot/"
    echo "  2. 在 1Panel 文件管理中上传"
    echo "  3. 解压到 $INSTALL_DIR"
    echo ""
    echo "方式 3 - Git 克隆："
    echo "  cd $INSTALL_DIR"
    echo "  git clone <你的仓库地址> ."
    echo ""
    echo "上传完成后，重新运行此脚本的部署步骤"
    exit 0
fi

# 步骤 8: 创建数据目录
mkdir -p data
chmod -R 755 data

# 步骤 9: 检查 Docker
echo ""
echo -e "${YELLOW}🐳 检查 Docker...${NC}"
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker 未安装${NC}"
    echo "请先在 1Panel 安装 Docker"
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}❌ Docker Compose 未安装${NC}"
    echo "请先在 1Panel 安装 Docker Compose"
    exit 1
fi

echo -e "${GREEN}✅ Docker 环境正常${NC}"

# 步骤 10: 启动服务
echo ""
echo -e "${YELLOW}🚀 启动服务...${NC}"
docker-compose down 2>/dev/null
docker-compose up -d

# 等待启动
echo -e "${YELLOW}⏳ 等待容器启动（30秒）...${NC}"
sleep 30

# 检查状态
if docker ps | grep -q tg-contact-bot; then
    echo -e "${GREEN}✅ 容器启动成功！${NC}"
else
    echo -e "${RED}❌ 容器启动失败${NC}"
    echo "查看日志: docker logs tg-contact-bot"
    exit 1
fi

# 步骤 11: 配置防火墙
echo ""
echo -e "${YELLOW}🔒 配置防火墙...${NC}"
if command -v firewall-cmd &> /dev/null; then
    firewall-cmd --permanent --add-port=${web_port}/tcp 2>/dev/null
    firewall-cmd --reload 2>/dev/null
    echo -e "${GREEN}✅ 防火墙规则已添加${NC}"
elif command -v ufw &> /dev/null; then
    ufw allow ${web_port}/tcp 2>/dev/null
    echo -e "${GREEN}✅ 防火墙规则已添加${NC}"
else
    echo -e "${YELLOW}⚠️  请手动开放端口 ${web_port}${NC}"
fi

# 获取服务器 IP
SERVER_IP=$(curl -s ifconfig.me || hostname -I | awk '{print $1}')

# 完成
echo ""
echo "======================================"
echo -e "${GREEN}🎉 部署完成！${NC}"
echo "======================================"
echo ""
echo -e "${GREEN}📱 Bot 信息:${NC}"
echo "  Token: ${bot_token:0:20}..."
echo "  管理员 ID: $admin_id"
echo ""
echo -e "${GREEN}🌐 Web 后台访问:${NC}"
echo "  内网: http://localhost:$web_port"
echo "  外网: http://$SERVER_IP:$web_port"
echo "  用户名: $web_user"
echo "  密码: $web_pass"
echo ""
echo -e "${GREEN}📂 项目目录:${NC}"
echo "  $INSTALL_DIR"
echo ""
echo -e "${GREEN}📋 下一步操作:${NC}"
echo "  1. 在 Telegram 搜索你的 Bot"
echo "  2. 发送 /start 启动对话"
echo "  3. 测试发送消息"
echo "  4. 访问 Web 后台添加关键词"
echo ""
echo -e "${YELLOW}🔧 常用命令:${NC}"
echo "  查看日志: docker logs -f tg-contact-bot"
echo "  重启服务: cd $INSTALL_DIR && docker-compose restart"
echo "  停止服务: cd $INSTALL_DIR && docker-compose down"
echo "  更新配置: cd $INSTALL_DIR && nano .env"
echo ""
echo -e "${YELLOW}🔒 安全建议:${NC}"
echo "  1. 在 1Panel 配置反向代理"
echo "  2. 启用 HTTPS (Let's Encrypt)"
echo "  3. 定期备份 $INSTALL_DIR/data/"
echo ""
echo -e "${GREEN}🎊 祝你使用愉快！${NC}"
echo ""
