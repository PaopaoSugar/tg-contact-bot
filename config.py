import os
from dotenv import load_dotenv

load_dotenv()


class Config:
    """应用配置"""

    # Telegram Bot
    BOT_TOKEN = os.getenv('BOT_TOKEN')
    ADMIN_IDS = [int(id.strip()) for id in os.getenv('ADMIN_IDS', '').split(',') if id.strip()]

    # Web 后台
    WEB_USERNAME = os.getenv('WEB_USERNAME', 'admin')
    WEB_PASSWORD = os.getenv('WEB_PASSWORD', 'admin123')
    SECRET_KEY = os.getenv('SECRET_KEY', 'dev-secret-key-change-in-production')
    WEB_HOST = os.getenv('WEB_HOST', '0.0.0.0')
    WEB_PORT = int(os.getenv('WEB_PORT', 5000))

    # 数据库
    DATABASE_URL = os.getenv('DATABASE_URL', 'sqlite:///data/bot.db')

    @classmethod
    def validate(cls):
        """验证必需的配置"""
        if not cls.BOT_TOKEN:
            raise ValueError("BOT_TOKEN 未设置")
        if not cls.ADMIN_IDS:
            raise ValueError("ADMIN_IDS 未设置")
        return True
