# TG Contact Bot - API 文档

## 📡 API 概览

Web 后台提供 RESTful API 接口，用于管理关键词、查看消息、管理用户等。

**Base URL**: `http://your-server:5000`

**认证方式**: Session Cookie (需要先登录)

---

## 🔐 认证接口

### 登录

**POST** `/login`

登录 Web 后台，获取 Session。

**请求参数** (Form Data):
```
username: string  # 用户名
password: string  # 密码
```

**响应**:
```
重定向到首页或 next 参数指定的页面
```

**示例**:
```bash
curl -X POST http://localhost:5000/login \
  -d "username=admin&password=admin123"
```

---

### 登出

**GET** `/logout`

退出登录。

**响应**:
```
重定向到登录页
```

---

## 🔑 关键词管理接口

### 获取关键词列表

**GET** `/api/keywords`

获取所有关键词。

**请求参数**: 无

**响应**:
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "keyword": "广告",
      "is_active": true,
      "hit_count": 15,
      "created_at": "2024-01-01T10:00:00"
    }
  ]
}
```

**示例**:
```bash
curl -X GET http://localhost:5000/api/keywords \
  -H "Cookie: session=..."
```

---

### 添加关键词

**POST** `/api/keywords`

添加新的过滤关键词。

**请求参数** (JSON):
```json
{
  "keyword": "string"  # 关键词内容（必填）
}
```

**响应**:
```json
{
  "success": true,
  "message": "添加成功",
  "data": {
    "id": 1,
    "keyword": "广告",
    "is_active": true,
    "hit_count": 0,
    "created_at": "2024-01-01T10:00:00"
  }
}
```

**错误响应**:
```json
{
  "success": false,
  "message": "关键词已存在"
}
```

**示例**:
```bash
curl -X POST http://localhost:5000/api/keywords \
  -H "Content-Type: application/json" \
  -H "Cookie: session=..." \
  -d '{"keyword":"广告"}'
```

---

### 更新关键词

**PUT** `/api/keywords/<keyword_id>`

更新关键词状态（启用/禁用）。

**请求参数** (JSON):
```json
{
  "is_active": boolean  # true=启用, false=禁用
}
```

**响应**:
```json
{
  "success": true,
  "message": "更新成功",
  "data": {
    "id": 1,
    "keyword": "广告",
    "is_active": false,
    "hit_count": 15,
    "created_at": "2024-01-01T10:00:00"
  }
}
```

**示例**:
```bash
curl -X PUT http://localhost:5000/api/keywords/1 \
  -H "Content-Type: application/json" \
  -H "Cookie: session=..." \
  -d '{"is_active":false}'
```

---

### 删除关键词

**DELETE** `/api/keywords/<keyword_id>`

删除指定关键词。

**请求参数**: 无

**响应**:
```json
{
  "success": true,
  "message": "删除成功"
}
```

**示例**:
```bash
curl -X DELETE http://localhost:5000/api/keywords/1 \
  -H "Cookie: session=..."
```

---

## 💬 消息管理接口

### 获取消息列表

**GET** `/api/messages`

获取消息列表（支持分页和筛选）。

**请求参数** (Query String):
```
page: integer          # 页码，默认 1
per_page: integer      # 每页数量，默认 50
user_id: integer       # 按用户 ID 筛选（可选）
is_filtered: string    # "true"=仅拦截, "false"=仅正常（可选）
```

**响应**:
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "user_telegram_id": 123456789,
      "message_text": "你好，我想咨询一下",
      "is_from_admin": false,
      "is_filtered": false,
      "filter_reason": null,
      "created_at": "2024-01-01T10:00:00",
      "user": {
        "id": 1,
        "telegram_id": 123456789,
        "username": "testuser",
        "first_name": "Test",
        "last_name": "User",
        "is_blocked": false
      }
    }
  ],
  "total": 100,
  "page": 1,
  "per_page": 50
}
```

**示例**:
```bash
# 获取第一页
curl -X GET "http://localhost:5000/api/messages?page=1&per_page=50" \
  -H "Cookie: session=..."

# 仅获取拦截消息
curl -X GET "http://localhost:5000/api/messages?is_filtered=true" \
  -H "Cookie: session=..."

# 按用户筛选
curl -X GET "http://localhost:5000/api/messages?user_id=123456789" \
  -H "Cookie: session=..."
```

---

## 👥 用户管理接口

### 获取用户列表

**GET** `/api/users`

获取所有用户列表。

**请求参数**: 无

**响应**:
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "telegram_id": 123456789,
      "username": "testuser",
      "first_name": "Test",
      "last_name": "User",
      "is_blocked": false,
      "created_at": "2024-01-01T10:00:00",
      "message_count": 25
    }
  ]
}
```

**示例**:
```bash
curl -X GET http://localhost:5000/api/users \
  -H "Cookie: session=..."
```

---

### 拉黑/解除拉黑用户

**POST** `/api/users/<telegram_id>/block`

拉黑或解除拉黑指定用户。

**请求参数** (JSON):
```json
{
  "is_blocked": boolean  # true=拉黑, false=解除拉黑
}
```

**响应**:
```json
{
  "success": true,
  "message": "操作成功"
}
```

**示例**:
```bash
# 拉黑用户
curl -X POST http://localhost:5000/api/users/123456789/block \
  -H "Content-Type: application/json" \
  -H "Cookie: session=..." \
  -d '{"is_blocked":true}'

# 解除拉黑
curl -X POST http://localhost:5000/api/users/123456789/block \
  -H "Content-Type: application/json" \
  -H "Cookie: session=..." \
  -d '{"is_blocked":false}'
```

---

## 📊 页面路由

### 仪表盘

**GET** `/`

显示统计数据仪表盘。

**需要登录**: 是

---

### 关键词管理页

**GET** `/keywords`

显示关键词管理页面。

**需要登录**: 是

---

### 聊天记录页

**GET** `/messages`

显示聊天记录页面。

**需要登录**: 是

---

### 拦截记录页

**GET** `/filtered`

显示拦截记录页面。

**需要登录**: 是

---

### 用户管理页

**GET** `/users`

显示用户管理页面。

**需要登录**: 是

---

## 🔧 使用示例

### Python 示例

```python
import requests

# 基础 URL
BASE_URL = "http://localhost:5000"

# 创建会话
session = requests.Session()

# 1. 登录
login_data = {
    'username': 'admin',
    'password': 'admin123'
}
response = session.post(f"{BASE_URL}/login", data=login_data)

# 2. 获取关键词列表
response = session.get(f"{BASE_URL}/api/keywords")
keywords = response.json()['data']
print(f"关键词数量: {len(keywords)}")

# 3. 添加关键词
new_keyword = {'keyword': '测试关键词'}
response = session.post(f"{BASE_URL}/api/keywords", json=new_keyword)
print(response.json())

# 4. 获取消息列表
response = session.get(f"{BASE_URL}/api/messages?page=1&per_page=10")
messages = response.json()
print(f"总消息数: {messages['total']}")

# 5. 拉黑用户
block_data = {'is_blocked': True}
response = session.post(f"{BASE_URL}/api/users/123456789/block", json=block_data)
print(response.json())
```

---

### JavaScript 示例

```javascript
// 使用 Axios

const BASE_URL = 'http://localhost:5000';

// 1. 登录（注意：需要处理跨域和 Cookie）
async function login() {
  const formData = new FormData();
  formData.append('username', 'admin');
  formData.append('password', 'admin123');
  
  await axios.post(`${BASE_URL}/login`, formData, {
    withCredentials: true
  });
}

// 2. 获取关键词
async function getKeywords() {
  const response = await axios.get(`${BASE_URL}/api/keywords`, {
    withCredentials: true
  });
  console.log('关键词:', response.data.data);
}

// 3. 添加关键词
async function addKeyword(keyword) {
  const response = await axios.post(
    `${BASE_URL}/api/keywords`,
    { keyword },
    { withCredentials: true }
  );
  console.log('添加结果:', response.data);
}

// 4. 获取消息
async function getMessages(page = 1) {
  const response = await axios.get(
    `${BASE_URL}/api/messages?page=${page}&per_page=50`,
    { withCredentials: true }
  );
  console.log('消息:', response.data);
}

// 使用示例
(async () => {
  await login();
  await getKeywords();
  await addKeyword('测试');
  await getMessages();
})();
```

---

### cURL 完整示例

```bash
#!/bin/bash

BASE_URL="http://localhost:5000"
COOKIE_FILE="cookies.txt"

# 1. 登录（保存 Cookie）
curl -X POST "$BASE_URL/login" \
  -c "$COOKIE_FILE" \
  -d "username=admin&password=admin123"

# 2. 获取关键词列表
curl -X GET "$BASE_URL/api/keywords" \
  -b "$COOKIE_FILE"

# 3. 添加关键词
curl -X POST "$BASE_URL/api/keywords" \
  -b "$COOKIE_FILE" \
  -H "Content-Type: application/json" \
  -d '{"keyword":"测试关键词"}'

# 4. 启用/禁用关键词
curl -X PUT "$BASE_URL/api/keywords/1" \
  -b "$COOKIE_FILE" \
  -H "Content-Type: application/json" \
  -d '{"is_active":false}'

# 5. 获取消息列表
curl -X GET "$BASE_URL/api/messages?page=1&per_page=10" \
  -b "$COOKIE_FILE"

# 6. 获取拦截消息
curl -X GET "$BASE_URL/api/messages?is_filtered=true" \
  -b "$COOKIE_FILE"

# 7. 拉黑用户
curl -X POST "$BASE_URL/api/users/123456789/block" \
  -b "$COOKIE_FILE" \
  -H "Content-Type: application/json" \
  -d '{"is_blocked":true}'

# 8. 删除关键词
curl -X DELETE "$BASE_URL/api/keywords/1" \
  -b "$COOKIE_FILE"

# 清理
rm "$COOKIE_FILE"
```

---

## 🚨 错误响应

所有 API 在出错时返回统一格式：

```json
{
  "success": false,
  "message": "错误描述"
}
```

**常见错误码**:
- `400` - 请求参数错误
- `401` - 未登录
- `404` - 资源不存在
- `500` - 服务器内部错误

---

## 🔐 安全注意事项

1. **HTTPS**: 生产环境必须使用 HTTPS
2. **CORS**: 默认不允许跨域，需要时在 `web/app.py` 配置
3. **Rate Limit**: 建议配置 Nginx 限流
4. **强密码**: 使用强密码保护 Web 后台
5. **Session**: 定期清理过期 Session

---

## 📝 开发建议

1. **认证**: 所有 API 请求必须先登录
2. **Content-Type**: POST/PUT 请求使用 `application/json`
3. **分页**: 大数据量接口支持分页，避免一次性获取
4. **错误处理**: 始终检查 `success` 字段
5. **Session**: 保持 Cookie 以维持登录状态

---

## 🎯 扩展 API

如需添加新接口，编辑 `web/routes.py`:

```python
@bp.route('/api/custom', methods=['GET'])
@login_required
def custom_api():
    # 你的逻辑
    return jsonify({
        'success': True,
        'data': {}
    })
```

---

**完整 API 列表**:
- ✅ 认证接口 (2 个)
- ✅ 关键词接口 (4 个)
- ✅ 消息接口 (1 个)
- ✅ 用户接口 (2 个)
- ✅ 页面路由 (5 个)

更多功能正在开发中...
