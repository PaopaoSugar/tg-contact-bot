from datetime import datetime
from sqlalchemy import Column, Integer, String, Text, Boolean, DateTime, create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker

Base = declarative_base()


class User(Base):
    """用户表"""
    __tablename__ = 'users'

    id = Column(Integer, primary_key=True)
    telegram_id = Column(Integer, unique=True, nullable=False, index=True)
    username = Column(String(255))
    first_name = Column(String(255))
    last_name = Column(String(255))
    is_blocked = Column(Boolean, default=False)  # 是否被拉黑
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    def to_dict(self):
        return {
            'id': self.id,
            'telegram_id': self.telegram_id,
            'username': self.username,
            'first_name': self.first_name,
            'last_name': self.last_name,
            'is_blocked': self.is_blocked,
            'created_at': self.created_at.isoformat() if self.created_at else None,
        }


class Message(Base):
    """消息表"""
    __tablename__ = 'messages'

    id = Column(Integer, primary_key=True)
    user_telegram_id = Column(Integer, nullable=False, index=True)
    message_text = Column(Text, nullable=False)
    is_from_admin = Column(Boolean, default=False)  # True=管理员发的, False=用户发的
    is_filtered = Column(Boolean, default=False)  # 是否被过滤
    filter_reason = Column(String(500))  # 过滤原因（命中的关键词）
    created_at = Column(DateTime, default=datetime.utcnow, index=True)

    def to_dict(self):
        return {
            'id': self.id,
            'user_telegram_id': self.user_telegram_id,
            'message_text': self.message_text,
            'is_from_admin': self.is_from_admin,
            'is_filtered': self.is_filtered,
            'filter_reason': self.filter_reason,
            'created_at': self.created_at.isoformat() if self.created_at else None,
        }


class Keyword(Base):
    """关键词表"""
    __tablename__ = 'keywords'

    id = Column(Integer, primary_key=True)
    keyword = Column(String(255), nullable=False, unique=True, index=True)
    is_active = Column(Boolean, default=True)  # 是否启用
    hit_count = Column(Integer, default=0)  # 命中次数
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    def to_dict(self):
        return {
            'id': self.id,
            'keyword': self.keyword,
            'is_active': self.is_active,
            'hit_count': self.hit_count,
            'created_at': self.created_at.isoformat() if self.created_at else None,
        }


class Session(Base):
    """会话表 - 记录用户和管理员的对话关系"""
    __tablename__ = 'sessions'

    id = Column(Integer, primary_key=True)
    user_telegram_id = Column(Integer, nullable=False, index=True)
    admin_telegram_id = Column(Integer, nullable=False)
    last_message_at = Column(DateTime, default=datetime.utcnow)
    is_active = Column(Boolean, default=True)

    def to_dict(self):
        return {
            'id': self.id,
            'user_telegram_id': self.user_telegram_id,
            'admin_telegram_id': self.admin_telegram_id,
            'last_message_at': self.last_message_at.isoformat() if self.last_message_at else None,
            'is_active': self.is_active,
        }
