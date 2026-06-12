#!/bin/bash

# TG Contact Bot - 1Panel 快速部署脚本
# 使用方法：
# 1. 上传项目到服务器 /opt/tg-contact-bot
# 2. chmod +x deploy-1panel.sh
# 3. ./deploy-1panel.sh

set -e

echo "======================================"
echo "TG Contact Bot - 1Panel 部署脚本"
echo "======================================"
echo ""

# 检查是否在正确的目录
if [ ! -f "docker-compose.yml" ]; then
    echo "❌ 错误: 请在项目根目录执行此脚本"
    echo "当前目录: $(pwd)"
    exit 1
fi

echo "当前目录: $(pwd)"
echo ""

# 步骤 1: 检查 Docker
echo "📦 检查 Docker..."
if ! command -v docker &> /dev/null; then
    echo "❌ Docker 未安装"
    echo "请在 1Panel 中安装 Docker: 容器 → 设置 → 安装 Docker"
    exit 1
fi
echo "✅ Docker 已安装: $(docker --version)"
echo ""

# 步骤 2: 检查 Docker Compose
echo "📦 检查 Docker Compose..."
if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose 未安装"
    echo "请在 1Panel 中安装 Docker Compose"
    exit 1
fi
echo "✅ Docker Compose 已安装: $(docker-compose --version)"
echo ""

# 步骤 3: 配置环境变量
if [ ! -f .env ]; then
    echo "⚙️  创建配置文件..."
    cp .env.example .env
    echo ""
    echo "⚠️  请编辑 .env 文件配置以下信息："
    echo ""
    echo "必填项："
    echo "  BOT_TOKEN=你的Bot_Token"
    echo "  ADMIN_IDS=你的Telegram_ID"
    echo ""
    echo "可选项（建议修改）："
    echo "  WEB_USERNAME=admin"
    echo "  WEB_PASSWORD=修改为强密码"
    echo "  SECRET_KEY=随机字符串"
    echo ""
    echo "编辑完成后，重新运行此脚本"
    echo ""
    echo "编辑命令: nano .env 或 vi .env"
    exit 0
fi

# 检查必需的配置
source .env

if [ -z "$BOT_TOKEN" ] || [ "$BOT_TOKEN" == "your_bot_token_here" ]; then
    echo "❌ 错误: BOT_TOKEN 未配置"
    echo "请编辑 .env 文件: nano .env"
    exit 1
fi

if [ -z "$ADMIN_IDS" ] || [ "$ADMIN_IDS" == "123456789,987654321" ]; then
    echo "❌ 错误: ADMIN_IDS 未配置"
    echo "请编辑 .env 文件: nano .env"
    exit 1
fi

echo "✅ 配置文件检查通过"
echo ""

# 步骤 4: 创建数据目录
echo "📁 创建数据目录..."
mkdir -p data
chmod 755 data
echo "✅ 数据目录创建成功: $(pwd)/data"
echo ""

# 步骤 5: 停止旧容器（如果存在）
if docker ps -a | grep -q tg-contact-bot; then
    echo "🛑 停止旧容器..."
    docker-compose down
    echo "✅ 旧容器已停止"
    echo ""
fi

# 步骤 6: 构建并启动
echo "🚀 构建并启动容器..."
docker-compose up -d --build

# 等待容器启动
echo ""
echo "⏳ 等待容器启动..."
sleep 5

# 步骤 7: 检查容器状态
echo ""
echo "📊 检查容器状态..."
if docker ps | grep -q tg-contact-bot; then
    echo "✅ 容器运行中"
    echo ""
    docker ps | grep tg-contact-bot
else
    echo "❌ 容器启动失败"
    echo ""
    echo "查看错误日志:"
    docker-compose logs
    exit 1
fi

# 步骤 8: 显示日志（最后 20 行）
echo ""
echo "📜 容器日志（最后 20 行）："
echo "----------------------------------------"
docker-compose logs --tail=20
echo "----------------------------------------"
echo ""

# 步骤 9: 获取服务器 IP
SERVER_IP=$(hostname -I | awk '{print $1}')

# 完成
echo ""
echo "======================================"
echo "✅ 部署完成！"
echo "======================================"
echo ""
echo "📱 Bot 配置:"
echo "  Token: ${BOT_TOKEN:0:10}..."
echo "  管理员: $ADMIN_IDS"
echo ""
echo "🌐 Web 后台:"
echo "  内网访问: http://localhost:5000"
echo "  外网访问: http://$SERVER_IP:5000"
echo "  用户名: $WEB_USERNAME"
echo "  密码: $WEB_PASSWORD"
echo ""
echo "📋 测试步骤:"
echo "  1. 在 Telegram 搜索你的 Bot"
echo "  2. 发送 /start 启动对话"
echo "  3. 发送测试消息"
echo "  4. 访问 Web 后台查看"
echo ""
echo "🔧 常用命令:"
echo "  查看日志: docker-compose logs -f"
echo "  停止服务: docker-compose down"
echo "  重启服务: docker-compose restart"
echo "  进入容器: docker exec -it tg-contact-bot bash"
echo ""
echo "🔒 安全建议:"
echo "  1. 修改 .env 中的 WEB_PASSWORD"
echo "  2. 使用 1Panel 配置反向代理和 HTTPS"
echo "  3. 定期备份 data/ 目录"
echo ""
echo "📖 详细文档:"
echo "  1Panel 部署: cat 1PANEL-DEPLOY.md"
echo "  使用指南: cat QUICKSTART.md"
echo ""
echo "🎉 祝你使用愉快！"
echo ""
