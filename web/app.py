import logging
from flask import Flask, render_template, request, redirect, url_for, flash
from flask_login import LoginManager, login_user, logout_user, login_required
from flask_cors import CORS
from config import Config
from database.db import db
from web.auth import WebUser
from web.routes import bp

# 配置日志
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# 创建 Flask 应用
app = Flask(__name__)
app.config['SECRET_KEY'] = Config.SECRET_KEY
CORS(app)

# 初始化 Flask-Login
login_manager = LoginManager()
login_manager.init_app(app)
login_manager.login_view = 'login'
login_manager.login_message = '请先登录'


@login_manager.user_loader
def load_user(user_id):
    return WebUser.get(user_id)


@app.route('/login', methods=['GET', 'POST'])
def login():
    """登录页面"""
    if request.method == 'POST':
        username = request.form.get('username')
        password = request.form.get('password')

        if WebUser.verify(username, password):
            user = WebUser(username)
            login_user(user, remember=True)
            next_page = request.args.get('next')
            return redirect(next_page or url_for('main.index'))
        else:
            flash('用户名或密码错误', 'error')

    return render_template('login.html')


@app.route('/logout')
@login_required
def logout():
    """登出"""
    logout_user()
    return redirect(url_for('login'))


# 注册蓝图
app.register_blueprint(bp)


if __name__ == '__main__':
    # 初始化数据库
    db.init_db()
    logger.info("数据库初始化完成")

    # 启动 Flask
    logger.info(f"Web 后台启动: http://{Config.WEB_HOST}:{Config.WEB_PORT}")
    app.run(
        host=Config.WEB_HOST,
        port=Config.WEB_PORT,
        debug=True
    )
