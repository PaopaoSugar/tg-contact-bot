import os
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, scoped_session
from database.models import Base
from config import Config


class Database:
    """数据库管理类"""

    def __init__(self):
        # 确保数据目录存在
        db_path = Config.DATABASE_URL.replace('sqlite:///', '')
        os.makedirs(os.path.dirname(db_path) if os.path.dirname(db_path) else 'data', exist_ok=True)

        # 创建引擎
        self.engine = create_engine(
            Config.DATABASE_URL,
            echo=False,
            connect_args={'check_same_thread': False} if 'sqlite' in Config.DATABASE_URL else {}
        )

        # 创建会话工厂
        self.SessionLocal = scoped_session(sessionmaker(
            autocommit=False,
            autoflush=False,
            bind=self.engine
        ))

    def init_db(self):
        """初始化数据库表"""
        Base.metadata.create_all(bind=self.engine)

    def get_session(self):
        """获取数据库会话"""
        return self.SessionLocal()

    def close_session(self):
        """关闭会话"""
        self.SessionLocal.remove()


# 全局数据库实例
db = Database()
