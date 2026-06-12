import asyncio
import logging
from aiogram import Bot, Dispatcher
from aiogram.client.default import DefaultBotProperties
from aiogram.enums import ParseMode
from config import Config
from database.db import db
from bot.handlers import router

# 配置日志
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)


async def main():
    """主函数"""
    try:
        # 验证配置
        Config.validate()
        logger.info("配置验证通过")

        # 初始化数据库
        db.init_db()
        logger.info("数据库初始化完成")

        # 创建 Bot 实例
        bot = Bot(
            token=Config.BOT_TOKEN,
            default=DefaultBotProperties(parse_mode=ParseMode.MARKDOWN)
        )

        # 创建 Dispatcher
        dp = Dispatcher()
        dp.include_router(router)

        logger.info("Bot 启动中...")
        logger.info(f"管理员 ID: {Config.ADMIN_IDS}")

        # 启动轮询
        await dp.start_polling(bot, allowed_updates=dp.resolve_used_update_types())

    except Exception as e:
        logger.error(f"Bot 启动失败: {e}")
        raise
    finally:
        await bot.session.close()


if __name__ == '__main__':
    try:
        asyncio.run(main())
    except KeyboardInterrupt:
        logger.info("Bot 已停止")
