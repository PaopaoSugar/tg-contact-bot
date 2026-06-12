from flask import Blueprint, render_template, request, jsonify, redirect, url_for, flash
from flask_login import login_required, current_user
from database.db import db
from database.models import User, Message, Keyword, Session
from sqlalchemy import desc, func
from datetime import datetime, timedelta

bp = Blueprint('main', __name__)


@bp.route('/')
@login_required
def index():
    """首页 - 直接跳转到关键词管理"""
    return redirect(url_for('main.keywords'))


@bp.route('/keywords')
@login_required
def keywords():
    """关键词管理页面"""
    return render_template('keywords.html')


@bp.route('/api/keywords', methods=['GET'])
@login_required
def get_keywords():
    """获取所有关键词"""
    session = db.get_session()
    try:
        keywords = session.query(Keyword).order_by(desc(Keyword.created_at)).all()
        return jsonify({
            'success': True,
            'data': [k.to_dict() for k in keywords]
        })
    finally:
        session.close()


@bp.route('/api/keywords', methods=['POST'])
@login_required
def add_keyword():
    """添加关键词"""
    data = request.get_json()
    keyword = data.get('keyword', '').strip()

    if not keyword:
        return jsonify({'success': False, 'message': '关键词不能为空'}), 400

    session = db.get_session()
    try:
        # 检查是否已存在
        existing = session.query(Keyword).filter(Keyword.keyword == keyword).first()
        if existing:
            return jsonify({'success': False, 'message': '关键词已存在'}), 400

        new_keyword = Keyword(keyword=keyword)
        session.add(new_keyword)
        session.commit()

        return jsonify({
            'success': True,
            'message': '添加成功',
            'data': new_keyword.to_dict()
        })
    except Exception as e:
        session.rollback()
        return jsonify({'success': False, 'message': f'添加失败: {str(e)}'}), 500
    finally:
        session.close()


@bp.route('/api/keywords/<int:keyword_id>', methods=['PUT'])
@login_required
def update_keyword(keyword_id):
    """更新关键词"""
    data = request.get_json()
    is_active = data.get('is_active')

    session = db.get_session()
    try:
        keyword = session.query(Keyword).filter(Keyword.id == keyword_id).first()
        if not keyword:
            return jsonify({'success': False, 'message': '关键词不存在'}), 404

        if is_active is not None:
            keyword.is_active = is_active

        session.commit()

        return jsonify({
            'success': True,
            'message': '更新成功',
            'data': keyword.to_dict()
        })
    except Exception as e:
        session.rollback()
        return jsonify({'success': False, 'message': f'更新失败: {str(e)}'}), 500
    finally:
        session.close()


@bp.route('/api/keywords/<int:keyword_id>', methods=['DELETE'])
@login_required
def delete_keyword(keyword_id):
    """删除关键词"""
    session = db.get_session()
    try:
        keyword = session.query(Keyword).filter(Keyword.id == keyword_id).first()
        if not keyword:
            return jsonify({'success': False, 'message': '关键词不存在'}), 404

        session.delete(keyword)
        session.commit()

        return jsonify({'success': True, 'message': '删除成功'})
    except Exception as e:
        session.rollback()
        return jsonify({'success': False, 'message': f'删除失败: {str(e)}'}), 500
    finally:
        session.close()


@bp.route('/messages')
@login_required
def messages():
    """消息历史页面"""
    return render_template('messages.html')


@bp.route('/api/messages', methods=['GET'])
@login_required
def get_messages():
    """获取消息列表"""
    page = request.args.get('page', 1, type=int)
    per_page = request.args.get('per_page', 50, type=int)
    user_id = request.args.get('user_id', type=int)
    is_filtered = request.args.get('is_filtered', type=str)

    session = db.get_session()
    try:
        query = session.query(Message)

        # 过滤条件
        if user_id:
            query = query.filter(Message.user_telegram_id == user_id)

        if is_filtered == 'true':
            query = query.filter(Message.is_filtered == True)
        elif is_filtered == 'false':
            query = query.filter(Message.is_filtered == False)

        # 总数
        total = query.count()

        # 分页
        messages = query.order_by(desc(Message.created_at)).limit(per_page).offset((page - 1) * per_page).all()

        # 获取用户信息
        user_ids = list(set([m.user_telegram_id for m in messages]))
        users = session.query(User).filter(User.telegram_id.in_(user_ids)).all()
        user_map = {u.telegram_id: u.to_dict() for u in users}

        # 组装数据
        data = []
        for msg in messages:
            msg_dict = msg.to_dict()
            msg_dict['user'] = user_map.get(msg.user_telegram_id, {})
            data.append(msg_dict)

        return jsonify({
            'success': True,
            'data': data,
            'total': total,
            'page': page,
            'per_page': per_page
        })
    finally:
        session.close()


@bp.route('/filtered')
@login_required
def filtered():
    """拦截记录页面"""
    return render_template('filtered.html')


@bp.route('/users')
@login_required
def users():
    """用户管理页面"""
    return render_template('users.html')


@bp.route('/api/users', methods=['GET'])
@login_required
def get_users():
    """获取用户列表"""
    session = db.get_session()
    try:
        users = session.query(User).order_by(desc(User.created_at)).all()

        # 获取每个用户的消息数
        data = []
        for user in users:
            user_dict = user.to_dict()
            message_count = session.query(Message).filter(
                Message.user_telegram_id == user.telegram_id,
                Message.is_filtered == False
            ).count()
            user_dict['message_count'] = message_count
            data.append(user_dict)

        return jsonify({
            'success': True,
            'data': data
        })
    finally:
        session.close()


@bp.route('/api/users/<int:telegram_id>/block', methods=['POST'])
@login_required
def block_user(telegram_id):
    """拉黑/解除拉黑用户"""
    data = request.get_json()
    is_blocked = data.get('is_blocked', True)

    session = db.get_session()
    try:
        user = session.query(User).filter(User.telegram_id == telegram_id).first()
        if not user:
            return jsonify({'success': False, 'message': '用户不存在'}), 404

        user.is_blocked = is_blocked
        session.commit()

        return jsonify({
            'success': True,
            'message': '操作成功'
        })
    except Exception as e:
        session.rollback()
        return jsonify({'success': False, 'message': f'操作失败: {str(e)}'}), 500
    finally:
        session.close()
