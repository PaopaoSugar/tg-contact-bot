from database.db import db
from database.models import Keyword


class KeywordFilter:
    """关键词过滤器"""

    @staticmethod
    def check_message(text: str) -> tuple[bool, str]:
        """
        检查消息是否包含过滤关键词

        Args:
            text: 消息文本

        Returns:
            (是否被过滤, 命中的关键词)
        """
        if not text:
            return False, ""

        session = db.get_session()
        try:
            # 获取所有启用的关键词
            keywords = session.query(Keyword).filter(Keyword.is_active == True).all()

            for keyword in keywords:
                if keyword.keyword.lower() in text.lower():
                    # 更新命中次数
                    keyword.hit_count += 1
                    session.commit()
                    return True, keyword.keyword

            return False, ""

        finally:
            session.close()

    @staticmethod
    def add_keyword(keyword: str) -> bool:
        """添加关键词"""
        session = db.get_session()
        try:
            # 检查是否已存在
            existing = session.query(Keyword).filter(Keyword.keyword == keyword).first()
            if existing:
                return False

            new_keyword = Keyword(keyword=keyword)
            session.add(new_keyword)
            session.commit()
            return True

        except Exception as e:
            session.rollback()
            print(f"添加关键词失败: {e}")
            return False
        finally:
            session.close()

    @staticmethod
    def get_all_keywords():
        """获取所有关键词"""
        session = db.get_session()
        try:
            return session.query(Keyword).all()
        finally:
            session.close()
