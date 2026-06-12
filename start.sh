#!/bin/bash

echo "======================================"
echo "TG Contact Bot - 启动脚本"
echo "======================================"
echo ""

# 检查 .env 文件
if [ ! -f .env ]; then
    echo "⚠️  .env 文件不存在，正在创建..."
    cp .env.example .env
    echo "✅ .env 文件已创建，请编辑此文件填入你的配置"
    echo ""
    echo "需要配置的项目："
    echo "  - BOT_TOKEN: 你的 Telegram Bot Token"
    echo "  - ADMIN_IDS: 管理员的 Telegram ID（多个用逗号分隔）"
    echo "  - WEB_USERNAME: 后台登录用户名"
    echo "  - WEB_PASSWORD: 后台登录密码"
    echo ""
    echo "请编辑 .env 文件后重新运行此脚本"
    exit 1
fi

# 检查必需的配置
source .env

if [ -z "$BOT_TOKEN" ] || [ "$BOT_TOKEN" == "your_bot_token_here" ]; then
    echo "❌ 错误: BOT_TOKEN 未配置"
    echo "请在 .env 文件中设置你的 Telegram Bot Token"
    exit 1
fi

if [ -z "$ADMIN_IDS" ] || [ "$ADMIN_IDS" == "123456789,987654321" ]; then
    echo "❌ 错误: ADMIN_IDS 未配置"
    echo "请在 .env 文件中设置管理员的 Telegram ID"
    exit 1
fi

echo "✅ 配置检查通过"
echo ""

# 创建数据目录
mkdir -p data

# 启动 Docker
echo "🚀 正在启动 Docker 容器..."
docker-compose up -d --build

echo ""
echo "======================================"
echo "✅ 启动完成！"
echo "======================================"
echo ""
echo "📱 Bot 已启动，请在 Telegram 中向你的 Bot 发送消息测试"
echo "🌐 Web 后台地址: http://localhost:5000"
echo "👤 默认用户名: $WEB_USERNAME"
echo "🔑 默认密码: $WEB_PASSWORD"
echo ""
echo "常用命令:"
echo "  查看日志: docker-compose logs -f"
echo "  停止服务: docker-compose down"
echo "  重启服务: docker-compose restart"
echo ""
