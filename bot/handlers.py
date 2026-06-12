from aiogram import Router, F
from aiogram.types import Message
from aiogram.filters import Command
from database.db import db
from database.models import User, Message as DBMessage, Session as DBSession
from bot.filters import KeywordFilter
from config import Config
from datetime import datetime

router = Router()


async def get_or_create_user(telegram_user) -> User:
    """获取或创建用户"""
    session = db.get_session()
    try:
        user = session.query(User).filter(User.telegram_id == telegram_user.id).first()
        if not user:
            user = User(
                telegram_id=telegram_user.id,
                username=telegram_user.username,
                first_name=telegram_user.first_name,
                last_name=telegram_user.last_name
            )
            session.add(user)
            session.commit()
            session.refresh(user)
        return user
    finally:
        session.close()


async def save_message(user_telegram_id: int, text: str, is_from_admin: bool = False,
                       is_filtered: bool = False, filter_reason: str = ""):
    """保存消息到数据库"""
    session = db.get_session()
    try:
        msg = DBMessage(
            user_telegram_id=user_telegram_id,
            message_text=text,
            is_from_admin=is_from_admin,
            is_filtered=is_filtered,
            filter_reason=filter_reason
        )
        session.add(msg)
        session.commit()
    finally:
        session.close()


@router.message(Command("start"))
async def cmd_start(message: Message):
    """处理 /start 命令"""
    await get_or_create_user(message.from_user)
    await message.answer(
        "👋 您好！\n\n"
        "我是联系机器人，您可以通过我向管理员发送消息。\n"
        "直接发送消息即可，管理员会尽快回复您。"
    )


@router.message(F.text, F.chat.type == "private")
async def handle_user_message(message: Message, bot):
    """处理用户消息"""
    user = message.from_user

    # 检查是否是管理员（管理员的消息是回复用户）
    if user.id in Config.ADMIN_IDS:
        await handle_admin_reply(message, bot)
        return

    # 检查用户是否被拉黑
    session = db.get_session()
    try:
        db_user = session.query(User).filter(User.telegram_id == user.id).first()
        if db_user and db_user.is_blocked:
            await message.answer("❌ 您已被屏蔽，无法发送消息。")
            return
    finally:
        session.close()

    # 获取或创建用户
    await get_or_create_user(user)

    # 关键词过滤
    is_filtered, keyword = KeywordFilter.check_message(message.text)

    if is_filtered:
        # 保存被过滤的消息
        await save_message(user.id, message.text, is_filtered=True, filter_reason=keyword)
        await message.answer("❌ 您的消息包含敏感词，无法发送。")
        return

    # 保存消息
    await save_message(user.id, message.text, is_from_admin=False)

    # 转发给管理员
    admin_id = Config.ADMIN_IDS[0]  # 默认转发给第一个管理员

    user_info = f"👤 用户: {user.first_name or ''} {user.last_name or ''}"
    if user.username:
        user_info += f" (@{user.username})"
    user_info += f"\n🆔 ID: `{user.id}`"

    await bot.send_message(
        admin_id,
        f"{user_info}\n\n💬 消息:\n{message.text}\n\n"
        f"---\n💡 直接回复此消息即可回复用户"
    )

    await message.answer("✅ 您的消息已发送给管理员，请等待回复。")


async def handle_admin_reply(message: Message, bot):
    """处理管理员回复"""
    # 管理员回复格式: 直接回复之前转发的消息，或使用 /reply <user_id> <message>

    # 如果是回复消息
    if message.reply_to_message and message.reply_to_message.text:
        # 从原消息中提取用户 ID
        text = message.reply_to_message.text
        if "🆔 ID:" in text:
            try:
                # 提取 ID（格式: 🆔 ID: `123456789`）
                user_id_str = text.split("🆔 ID:")[1].split("\n")[0].strip().replace("`", "")
                user_telegram_id = int(user_id_str)

                # 保存管理员消息
                await save_message(user_telegram_id, message.text, is_from_admin=True)

                # 转发给用户
                await bot.send_message(
                    user_telegram_id,
                    f"📩 管理员回复:\n\n{message.text}"
                )

                await message.answer("✅ 回复已发送")

            except Exception as e:
                await message.answer(f"❌ 发送失败: {e}")
    else:
        await message.answer(
            "💡 使用方法:\n"
            "直接回复用户的消息即可回复用户"
        )


@router.message(F.photo | F.video | F.document | F.voice | F.sticker)
async def handle_media(message: Message):
    """处理媒体消息"""
    await message.answer("❌ 暂不支持发送媒体文件，请发送文字消息。")
