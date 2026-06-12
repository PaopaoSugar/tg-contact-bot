#!/bin/bash

# TG Contact Bot - 超级简单一键部署脚本
# 使用方法：
# 1. 上传此脚本到服务器
# 2. chmod +x auto-deploy.sh
# 3. ./auto-deploy.sh

set -e

echo "======================================"
echo "  TG Contact Bot - 一键部署脚本"
echo "======================================"
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# ============================================
# 第一步：检查 OpenResty
# ============================================
echo -e "${BLUE}📋 检查 OpenResty 状态...${NC}"
if docker ps -a | grep -q openresty; then
    status=$(docker inspect --format='{{.State.Status}}' openresty 2>/dev/null || echo "unknown")
    echo -e "OpenResty 状态: ${YELLOW}$status${NC}"

    if [ "$status" != "running" ]; then
        echo -e "${YELLOW}⚠️  OpenResty 未正常运行，查看日志...${NC}"
        docker logs openresty --tail 30
        echo ""
        read -p "是否尝试重启 OpenResty? (y/n): " restart_choice
        if [ "$restart_choice" = "y" ]; then
            docker restart openresty
            sleep 3
            echo -e "${GREEN}✅ OpenResty 已重启${NC}"
        fi
    else
        echo -e "${GREEN}✅ OpenResty 运行正常${NC}"
    fi
else
    echo -e "${YELLOW}⚠️  未找到 OpenResty 容器${NC}"
fi
echo ""

# ============================================
# 第二步：检查项目目录
# ============================================
echo -e "${BLUE}📁 检查项目目录...${NC}"
PROJECT_DIR="/opt/tg-contact-bot"

if [ ! -d "$PROJECT_DIR" ]; then
    echo -e "${YELLOW}⚠️  项目目录不存在，创建中...${NC}"
    mkdir -p "$PROJECT_DIR"
fi

cd "$PROJECT_DIR"
echo -e "${GREEN}✅ 当前目录: $(pwd)${NC}"
echo ""

# ============================================
# 第三步：检查必需文件
# ============================================
echo -e "${BLUE}📦 检查项目文件...${NC}"

required_files=("docker-compose.yml" "Dockerfile" "requirements.txt" "config.py")
missing_files=()

for file in "${required_files[@]}"; do
    if [ ! -f "$file" ]; then
        missing_files+=("$file")
    fi
done

if [ ${#missing_files[@]} -gt 0 ]; then
    echo -e "${RED}❌ 缺少以下文件:${NC}"
    for file in "${missing_files[@]}"; do
        echo "  - $file"
    done
    echo ""
    echo -e "${YELLOW}请先上传完整的项目文件到 $PROJECT_DIR${NC}"
    echo ""
    echo "上传方法："
    echo "  1. 使用 1Panel 文件管理上传"
    echo "  2. 使用 SCP: scp -r tg-contact-bot/* root@134.185.98.143:/opt/tg-contact-bot/"
    exit 1
fi

echo -e "${GREEN}✅ 项目文件完整${NC}"
echo ""

# ============================================
# 第四步：配置 .env 文件
# ============================================
echo -e "${BLUE}⚙️  配置环境变量...${NC}"

if [ -f ".env" ]; then
    echo -e "${YELLOW}发现现有 .env 文件${NC}"
    cat .env
    echo ""
    read -p "是否重新配置? (y/n): " reconfig
    if [ "$reconfig" != "y" ]; then
        echo "保持现有配置"
    else
        rm .env
    fi
fi

if [ ! -f ".env" ]; then
    echo ""
    echo -e "${YELLOW}请输入配置信息：${NC}"
    echo ""

    # Bot Token
    while true; do
        read -p "Bot Token (从 @BotFather 获取): " BOT_TOKEN
        if [ -z "$BOT_TOKEN" ]; then
            echo -e "${RED}❌ Bot Token 不能为空${NC}"
        else
            break
        fi
    done

    # Admin ID
    while true; do
        read -p "管理员 Telegram ID (从 @userinfobot 获取): " ADMIN_IDS
        if [ -z "$ADMIN_IDS" ]; then
            echo -e "${RED}❌ 管理员 ID 不能为空${NC}"
        else
            break
        fi
    done

    # Web 用户名
    read -p "Web 后台用户名 [默认: admin]: " WEB_USERNAME
    WEB_USERNAME=${WEB_USERNAME:-admin}

    # Web 密码
    while true; do
        read -sp "Web 后台密码 (至少 6 位): " WEB_PASSWORD
        echo ""
        if [ ${#WEB_PASSWORD} -lt 6 ]; then
            echo -e "${RED}❌ 密码至少 6 位${NC}"
        else
            break
        fi
    done

    # 生成随机密钥
    SECRET_KEY=$(openssl rand -hex 32)

    # 创建 .env 文件
    cat > .env << EOF
# Telegram Bot 配置
BOT_TOKEN=$BOT_TOKEN
ADMIN_IDS=$ADMIN_IDS

# Web 后台配置
WEB_USERNAME=$WEB_USERNAME
WEB_PASSWORD=$WEB_PASSWORD
SECRET_KEY=$SECRET_KEY

# 数据库
DATABASE_URL=sqlite:///data/bot.db

# 服务配置
WEB_HOST=0.0.0.0
WEB_PORT=5000
EOF

    echo -e "${GREEN}✅ .env 文件创建完成${NC}"
fi
echo ""

# ============================================
# 第五步：安装 Docker Compose
# ============================================
echo -e "${BLUE}🐳 检查 Docker Compose...${NC}"

if ! command -v docker-compose &> /dev/null; then
    echo -e "${YELLOW}⚠️  Docker Compose 未安装，正在安装...${NC}"
    curl -L "https://github.com/docker/compose/releases/download/v2.24.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose
    echo -e "${GREEN}✅ Docker Compose 安装完成${NC}"
else
    echo -e "${GREEN}✅ Docker Compose 已安装: $(docker-compose --version)${NC}"
fi
echo ""

# ============================================
# 第六步：创建必要目录
# ============================================
echo -e "${BLUE}📁 创建必要目录...${NC}"
mkdir -p data certs backups
chmod 755 data certs backups
echo -e "${GREEN}✅ 目录创建完成${NC}"
echo ""

# ============================================
# 第七步：启动服务
# ============================================
echo -e "${BLUE}🚀 启动服务...${NC}"

# 停止旧容器（如果存在）
if docker ps -a | grep -q tg-contact-bot; then
    echo "停止旧容器..."
    docker-compose down
fi

# 启动新容器
echo "构建并启动容器（首次构建需要 5-10 分钟）..."
docker-compose up -d --build

echo ""
echo -e "${YELLOW}⏳ 等待容器启动（30秒）...${NC}"
sleep 30

# ============================================
# 第八步：检查状态
# ============================================
echo ""
echo -e "${BLUE}📊 检查服务状态...${NC}"

if docker ps | grep -q tg-contact-bot; then
    echo -e "${GREEN}✅ 容器运行正常${NC}"
    echo ""
    docker ps | grep tg-contact-bot
    echo ""
else
    echo -e "${RED}❌ 容器启动失败${NC}"
    echo ""
    echo "查看错误日志:"
    docker logs tg-contact-bot --tail 50
    exit 1
fi

# ============================================
# 第九步：显示日志
# ============================================
echo ""
echo -e "${BLUE}📜 查看服务日志（最后 30 行）...${NC}"
echo "----------------------------------------"
docker logs tg-contact-bot --tail 30
echo "----------------------------------------"
echo ""

# ============================================
# 第十步：测试服务
# ============================================
echo -e "${BLUE}🧪 测试服务...${NC}"

# 测试端口
if netstat -tulpn | grep -q :5000; then
    echo -e "${GREEN}✅ 端口 5000 监听正常${NC}"
else
    echo -e "${RED}❌ 端口 5000 未监听${NC}"
fi

# 测试 HTTP 访问
if curl -s http://localhost:5000 > /dev/null; then
    echo -e "${GREEN}✅ HTTP 服务正常${NC}"
else
    echo -e "${RED}❌ HTTP 服务异常${NC}"
fi
echo ""

# ============================================
# 第十一步：Cloudflare 证书提示
# ============================================
echo -e "${BLUE}🔐 配置 Cloudflare 证书${NC}"
echo ""
echo "接下来需要配置 HTTPS 证书："
echo ""
echo "1. 在 Cloudflare 生成源证书"
echo "   - 登录 Cloudflare"
echo "   - SSL/TLS → 源服务器 → 创建证书"
echo ""
echo "2. 上传证书文件到服务器："
echo ""
echo "   方法A - 手动创建（推荐）："
echo "   nano $PROJECT_DIR/certs/cert.pem"
echo "   # 粘贴证书内容，Ctrl+X 保存"
echo ""
echo "   nano $PROJECT_DIR/certs/key.pem"
echo "   # 粘贴私钥内容，Ctrl+X 保存"
echo ""
echo "   方法B - 使用 1Panel 文件管理上传"
echo ""
read -p "是否现在配置证书? (y/n): " cert_choice

if [ "$cert_choice" = "y" ]; then
    echo ""
    echo "创建证书文件..."

    echo "请粘贴 Cloudflare 源证书内容（以 -----BEGIN CERTIFICATE----- 开头）："
    echo "粘贴完成后按 Ctrl+D"
    cat > certs/cert.pem

    echo ""
    echo "请粘贴私钥内容（以 -----BEGIN PRIVATE KEY----- 开头）："
    echo "粘贴完成后按 Ctrl+D"
    cat > certs/key.pem

    # 设置权限
    chmod 644 certs/cert.pem
    chmod 600 certs/key.pem

    echo -e "${GREEN}✅ 证书文件已保存${NC}"
else
    echo "稍后可以手动上传证书到: $PROJECT_DIR/certs/"
fi
echo ""

# ============================================
# 完成
# ============================================
SERVER_IP=$(curl -s ifconfig.me || hostname -I | awk '{print $1}')

echo ""
echo "======================================"
echo -e "${GREEN}✅ 部署完成！${NC}"
echo "======================================"
echo ""
echo -e "${GREEN}📱 Bot 配置:${NC}"
echo "  Token: ${BOT_TOKEN:0:15}..."
echo "  管理员: $ADMIN_IDS"
echo ""
echo -e "${GREEN}🌐 Web 后台访问:${NC}"
echo "  内网: http://localhost:5000"
echo "  外网: http://$SERVER_IP:5000"
echo "  HTTPS: https://bot.bbsman.com (配置证书后)"
echo ""
echo "  用户名: $WEB_USERNAME"
echo "  密码: $WEB_PASSWORD"
echo ""
echo -e "${GREEN}📋 下一步操作:${NC}"
echo "  1. 在 Telegram 搜索你的 Bot 并发送 /start"
echo "  2. 配置 1Panel Nginx 反向代理"
echo "  3. 访问 Web 后台添加关键词"
echo ""
echo -e "${GREEN}🔧 常用命令:${NC}"
echo "  查看日志: docker logs tg-contact-bot -f"
echo "  重启服务: docker-compose restart"
echo "  停止服务: docker-compose down"
echo "  查看状态: docker ps | grep tg-contact-bot"
echo ""
echo -e "${GREEN}📖 详细文档:${NC}"
echo "  查看: cat CLOUDFLARE-DEPLOY.md"
echo ""
echo -e "${GREEN}🎉 祝你使用愉快！${NC}"
echo ""
