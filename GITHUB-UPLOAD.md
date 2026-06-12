# 如何上传到 GitHub

## 🚀 快速上传

### Step 1: 创建 GitHub 仓库

1. 访问：https://github.com
2. 点击右上角 `+` → `New repository`
3. 填写：
   - Repository name: `tg-contact-bot`
   - Description: `Telegram 双向联系机器人`
   - 选择 **Private**（推荐）
   - **不要**勾选任何初始化选项
4. 点击 `Create repository`

---

### Step 2: 本地推送

在项目目录打开 **Git Bash** 或 **PowerShell**：

```bash
cd D:\cc\tg-contact-bot

# 初始化 Git
git init

# 添加所有文件
git add .

# 提交
git commit -m "Initial commit: TG Contact Bot v1.0"

# 添加远程仓库（替换 YOUR_USERNAME）
git remote add origin https://github.com/YOUR_USERNAME/tg-contact-bot.git

# 推送到 GitHub
git branch -M main
git push -u origin main
```

---

### Step 3: 认证

推送时会要求输入：

**方式 1: 使用 Personal Access Token（推荐）**

1. GitHub → 右上角头像 → `Settings`
2. 左侧 → `Developer settings` → `Personal access tokens` → `Tokens (classic)`
3. `Generate new token (classic)`
4. 勾选 `repo`（所有权限）
5. 生成并复制 Token
6. 推送时输入：
   - Username: 你的 GitHub 用户名
   - Password: **粘贴 Token**（不是密码）

**方式 2: 使用 SSH（更方便）**

```bash
# 生成 SSH 密钥
ssh-keygen -t ed25519 -C "your@email.com"

# 复制公钥
cat ~/.ssh/id_ed25519.pub

# 添加到 GitHub
# Settings → SSH and GPG keys → New SSH key
```

然后使用 SSH URL：
```bash
git remote set-url origin git@github.com:YOUR_USERNAME/tg-contact-bot.git
git push -u origin main
```

---

## 📝 完整命令（复制粘贴）

**替换 `YOUR_USERNAME` 为你的 GitHub 用户名**：

```bash
cd D:\cc\tg-contact-bot
git init
git add .
git commit -m "Initial commit: TG Contact Bot v1.0"
git remote add origin https://github.com/YOUR_USERNAME/tg-contact-bot.git
git branch -M main
git push -u origin main
```

---

## ✅ 验证上传成功

访问：`https://github.com/YOUR_USERNAME/tg-contact-bot`

应该看到所有文件！

---

## 🔄 后续更新

修改代码后推送更新：

```bash
cd D:\cc\tg-contact-bot
git add .
git commit -m "更新说明"
git push
```

---

## ⚠️ 注意事项

1. **`.env` 文件已被忽略**（包含敏感信息）
2. **`data/` 目录已被忽略**（数据库文件）
3. 确保 `.gitignore` 存在并包含：
   ```
   .env
   data/
   __pycache__/
   *.pyc
   .DS_Store
   ```

---

## 📦 克隆仓库

其他人克隆你的项目：

```bash
git clone https://github.com/YOUR_USERNAME/tg-contact-bot.git
cd tg-contact-bot
cp .env.example .env
nano .env  # 填入配置
docker-compose up -d
```

---

## 🎯 完成后

1. ✅ 项目已上传到 GitHub
2. ✅ 可以在任何地方克隆使用
3. ✅ 代码安全备份
4. ✅ 可以分享给其他人

---

**需要帮助？查看：https://docs.github.com/zh**
