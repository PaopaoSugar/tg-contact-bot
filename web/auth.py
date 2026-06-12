from flask_login import UserMixin
from werkzeug.security import check_password_hash
from config import Config


class WebUser(UserMixin):
    """Web 后台用户类"""

    def __init__(self, username):
        self.id = username
        self.username = username

    @staticmethod
    def verify(username: str, password: str) -> bool:
        """验证用户名和密码"""
        return username == Config.WEB_USERNAME and password == Config.WEB_PASSWORD

    @staticmethod
    def get(username: str):
        """获取用户"""
        if username == Config.WEB_USERNAME:
            return WebUser(username)
        return None
