# 贡献指南

感谢你对 TG Contact Bot 项目的关注！🎉

## 🤝 如何贡献

### 1. Fork 仓库

点击右上角 `Fork` 按钮，将项目复制到你的账号下。

### 2. 克隆到本地

```bash
git clone https://github.com/你的用户名/tg-contact-bot.git
cd tg-contact-bot
```

### 3. 创建分支

```bash
git checkout -b feature/your-feature-name
```

分支命名规范：
- `feature/xxx` - 新功能
- `fix/xxx` - Bug 修复
- `docs/xxx` - 文档更新
- `style/xxx` - 代码格式调整
- `refactor/xxx` - 代码重构

### 4. 进行修改

在本地进行代码修改。

### 5. 提交更改

```bash
git add .
git commit -m "描述你的修改"
```

提交信息规范：
- `feat: 添加新功能`
- `fix: 修复 Bug`
- `docs: 更新文档`
- `style: 代码格式调整`
- `refactor: 代码重构`
- `test: 添加测试`

### 6. 推送到 GitHub

```bash
git push origin feature/your-feature-name
```

### 7. 提交 Pull Request

1. 访问你 Fork 的仓库
2. 点击 `Pull Request` → `New Pull Request`
3. 填写 PR 描述
4. 提交等待审核

## 📋 贡献内容

欢迎以下贡献：

### 🐛 Bug 修复
- 修复已知问题
- 提高稳定性
- 错误处理优化

### ✨ 新功能
- 消息类型支持（图片、语音、视频等）
- 自动回复功能
- 多管理员支持
- 消息模板
- 数据统计和报表

### 📝 文档改进
- 补充使用说明
- 添加示例
- 翻译文档
- 修正错误

### 🎨 UI/UX 优化
- 界面美化
- 交互优化
- 响应式改进
- 暗色主题

### 🌍 国际化
- 多语言支持
- 时区处理
- 本地化适配

## 🧪 代码规范

### Python 代码
- 使用 4 个空格缩进
- 遵循 PEP 8 规范
- 添加必要的注释
- 函数和类要有文档字符串

```python
def example_function(param1: str, param2: int) -> bool:
    """
    函数说明
    
    Args:
        param1: 参数1说明
        param2: 参数2说明
        
    Returns:
        返回值说明
    """
    pass
```

### 前端代码
- 使用 2 个空格缩进
- 保持代码整洁
- 添加必要的注释

## 🧪 测试

在提交前请确保：

1. **代码可以运行**
   ```bash
   docker-compose up -d
   ```

2. **没有明显的错误**
   ```bash
   docker logs tg-contact-bot
   ```

3. **功能正常工作**
   - 测试新功能
   - 确保没有破坏现有功能

## 📝 Pull Request 规范

### PR 标题
- `feat: 添加图片消息支持`
- `fix: 修复关键词过滤大小写问题`
- `docs: 更新部署文档`

### PR 描述

请包含：

```markdown
## 变更类型
- [ ] Bug 修复
- [ ] 新功能
- [ ] 文档更新
- [ ] 代码重构

## 变更说明
简要描述你的修改

## 相关 Issue
Closes #123

## 测试
- [ ] 本地测试通过
- [ ] Docker 测试通过

## 截图（如果适用）
添加截图展示变更
```

## ❌ 不接受的贡献

- 包含恶意代码
- 未经测试的代码
- 与项目无关的修改
- 违反开源协议的内容

## 🎯 优先处理

以下贡献会优先审核：

- 🐛 Bug 修复（特别是安全问题）
- 📝 文档补充和改进
- ✨ 高需求功能
- 🌍 多语言支持

## 💬 讨论

有想法但不确定如何实现？

1. 提交 [Issue](https://github.com/YOUR_USERNAME/tg-contact-bot/issues) 讨论
2. 等待反馈后再开始编码
3. 避免重复工作

## 📧 联系方式

- GitHub Issues: 提问和讨论
- Pull Requests: 提交代码
- Discussions: 功能建议和讨论

## 🙏 致谢

感谢所有贡献者的付出！

你的名字会出现在：
- README.md 贡献者列表
- 项目 Contributors 页面

---

**再次感谢你的贡献！🎉**
