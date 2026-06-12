# TG Contact Bot - 完整文档索引

## 📚 文档导航

根据你的需求选择对应的文档：

| 我想... | 查看文档 | 说明 |
|---------|---------|------|
| 🚀 **快速开始使用** | [QUICKSTART.md](QUICKSTART.md) | 新手友好的快速入门指南 |
| 🎛️ **1Panel 部署** | [1PANEL-QUICK.md](1PANEL-QUICK.md) | 1Panel 快速部署（推荐） |
| 🐳 **Docker 部署** | [DEPLOY.md](DEPLOY.md) | 完整的部署文档 |
| 📖 **了解项目** | [README.md](README.md) | 项目说明和功能介绍 |
| 🔧 **日常维护** | [MAINTENANCE.md](MAINTENANCE.md) | 维护和优化指南 |
| 🔌 **API 接口** | [API.md](API.md) | Web API 接口文档 |
| 📊 **项目总结** | [PROJECT-SUMMARY.md](PROJECT-SUMMARY.md) | 完整的项目总结 |

---

## 📁 完整文件列表

### 核心代码文件（13 个）

```
bot/                          # Telegram Bot 核心
├── __init__.py              # 模块初始化
├── main.py                  # Bot 主程序入口
├── handlers.py              # 消息处理器（用户消息、管理员回复）
└── filters.py               # 关键词过滤器

web/                         # Web 后台
├── __init__.py             # 模块初始化
├── app.py                  # Flask 应用主程序
├── routes.py               # API 路由（8 个接口）
├── auth.py                 # 用户认证
└── templates/              # 前端模板（6 个页面）
    ├── base.html           # 基础布局模板
    ├── login.html          # 登录页
    ├── index.html          # 仪表盘（统计数据）
    ├── keywords.html       # 关键词管理
    ├── messages.html       # 聊天记录
    ├── filtered.html       # 拦截记录
    └── users.html          # 用户管理

database/                    # 数据库层
├── __init__.py             # 模块初始化
├── models.py               # 数据模型（4 个表）
└── db.py                   # 数据库连接管理
```

### 配置文件（8 个）

```
config.py                    # 配置管理类
requirements.txt             # Python 依赖包列表
.env.example                 # 环境变量模板
.gitignore                   # Git 忽略规则
Dockerfile                   # Docker 镜像定义
docker-compose.yml           # Docker 编排配置
keywords-template.txt        # 关键词批量导入模板
```

### 脚本文件（5 个）

```
start.sh                     # 启动脚本（Linux/Mac）
deploy-1panel.sh             # 1Panel 部署脚本
install-1panel.sh            # 1Panel 一键安装脚本
monitor.sh                   # 监控和维护脚本
db-manager.sh                # 数据库管理工具
import-keywords.sh           # 关键词批量导入工具
```

### 文档文件（8 个）

```
README.md                    # 项目说明（完整版）
QUICKSTART.md                # 快速启动指南
DEPLOY.md                    # 部署指南
1PANEL-QUICK.md              # 1Panel 快速部署
1PANEL-DEPLOY.md             # 1Panel 完整文档
MAINTENANCE.md               # 维护和优化指南
API.md                       # Web API 文档
PROJECT-SUMMARY.md           # 项目总结
INDEX.md                     # 文档索引（本文件）
```

---

## 🎯 快速查找

### 我想部署项目

**新手推荐路线**：
1. 阅读 [QUICKSTART.md](QUICKSTART.md) - 了解基本概念
2. 阅读 [1PANEL-QUICK.md](1PANEL-QUICK.md) - 1Panel 快速部署
3. 完成！

**高级用户路线**：
1. 阅读 [README.md](README.md) - 了解项目架构
2. 阅读 [DEPLOY.md](DEPLOY.md) - 选择部署方式
3. 配置并部署

---

### 我想维护项目

1. **日常维护** → [MAINTENANCE.md](MAINTENANCE.md)
   - 定期备份
   - 查看日志
   - 性能优化

2. **使用脚本**：
   - `./monitor.sh check` - 检查状态
   - `./db-manager.sh` - 数据库管理
   - `./import-keywords.sh` - 批量导入关键词

---

### 我想开发集成

1. **API 接口** → [API.md](API.md)
   - RESTful API
   - 认证方式
   - 使用示例

2. **数据模型** → [PROJECT-SUMMARY.md](PROJECT-SUMMARY.md)
   - 数据库表结构
   - 字段说明

---

### 我想了解技术细节

1. **项目架构** → [README.md](README.md)
   - 技术栈
   - 项目结构
   - 开发指南

2. **完整总结** → [PROJECT-SUMMARY.md](PROJECT-SUMMARY.md)
   - 代码统计
   - 功能清单
   - 文件列表

---

## 📖 文档详情

### 1. QUICKSTART.md - 快速启动指南

**适合人群**: 新手用户  
**阅读时间**: 10 分钟  
**内容**:
- ✅ 前置准备（获取 Bot Token 和 Telegram ID）
- ✅ 配置步骤（填写 .env 文件）
- ✅ 启动服务（Docker 一键启动）
- ✅ 测试流程（发送消息、添加关键词）
- ✅ 故障排查

---

### 2. 1PANEL-QUICK.md - 1Panel 快速部署

**适合人群**: 使用 1Panel 的用户  
**阅读时间**: 5 分钟  
**内容**:
- ✅ 通过 1Panel 界面上传和部署
- ✅ 创建 Docker Compose
- ✅ 配置反向代理和 HTTPS
- ✅ 开放端口
- ✅ 快速故障排查

---

### 3. 1PANEL-DEPLOY.md - 1Panel 完整文档

**适合人群**: 需要详细步骤的用户  
**阅读时间**: 20 分钟  
**内容**:
- ✅ 详细的上传和配置步骤
- ✅ 两种部署方式（Compose 和手动）
- ✅ 验证和测试
- ✅ 生产环境优化
- ✅ 完整的命令参考

---

### 4. DEPLOY.md - 部署指南

**适合人群**: 高级用户  
**阅读时间**: 30 分钟  
**内容**:
- ✅ 环境变量详解
- ✅ 多种部署方式
- ✅ 本地开发环境搭建
- ✅ 生产环境部署建议
- ✅ 安全配置
- ✅ 性能优化

---

### 5. README.md - 项目说明

**适合人群**: 所有用户  
**阅读时间**: 15 分钟  
**内容**:
- ✅ 功能特性列表
- ✅ 使用场景
- ✅ 技术架构
- ✅ 项目结构
- ✅ 快速开始
- ✅ 常见问题

---

### 6. MAINTENANCE.md - 维护指南

**适合人群**: 运维人员  
**阅读时间**: 25 分钟  
**内容**:
- ✅ 定期维护任务清单
- ✅ 监控脚本使用方法
- ✅ 数据库管理工具
- ✅ 性能优化技巧
- ✅ 安全加固措施
- ✅ 故障处理流程

---

### 7. API.md - API 文档

**适合人群**: 开发者  
**阅读时间**: 20 分钟  
**内容**:
- ✅ 所有 API 接口说明
- ✅ 请求/响应格式
- ✅ 认证方式
- ✅ Python/JavaScript/cURL 示例
- ✅ 错误处理
- ✅ 安全注意事项

---

### 8. PROJECT-SUMMARY.md - 项目总结

**适合人群**: 想全面了解项目的用户  
**阅读时间**: 15 分钟  
**内容**:
- ✅ 项目统计数据
- ✅ 已实现功能清单
- ✅ 完整文件列表
- ✅ 数据库设计
- ✅ 使用流程图
- ✅ 技术亮点

---

## 🛠️ 工具脚本说明

### monitor.sh - 监控和维护

**功能**:
- 检查容器状态
- 自动重启服务
- 备份数据库
- 清理日志
- 磁盘空间监控
- Telegram 告警

**用法**:
```bash
./monitor.sh check     # 检查状态
./monitor.sh restart   # 重启服务
./monitor.sh backup    # 备份数据库
./monitor.sh cleanup   # 清理日志
./monitor.sh auto      # 自动维护（定时任务用）
```

---

### db-manager.sh - 数据库管理

**功能**:
- 备份数据库
- 恢复数据库
- 导出数据（CSV）
- 清理旧数据
- 查看统计
- 完整性检查

**用法**:
```bash
./db-manager.sh             # 交互式菜单
./db-manager.sh backup      # 备份
./db-manager.sh restore     # 恢复
./db-manager.sh export      # 导出
./db-manager.sh cleanup     # 清理
./db-manager.sh stats       # 统计
./db-manager.sh check       # 检查
```

---

### import-keywords.sh - 批量导入关键词

**功能**:
- 从文本文件批量导入关键词
- 自动去重
- 导入统计

**用法**:
```bash
./import-keywords.sh                    # 使用默认模板
./import-keywords.sh my-keywords.txt   # 使用自定义文件
```

---

### install-1panel.sh - 一键安装

**功能**:
- 交互式配置
- 自动创建目录和配置文件
- 自动启动 Docker
- 配置防火墙
- 完整的安装检查

**用法**:
```bash
sudo ./install-1panel.sh
# 按提示输入配置信息
```

---

## 🎓 学习路径

### 路径 1: 快速上手（推荐新手）

1. ⏱️ **5 分钟**: 阅读 [README.md](README.md) 功能特性部分
2. ⏱️ **10 分钟**: 跟随 [QUICKSTART.md](QUICKSTART.md) 完成部署
3. ⏱️ **5 分钟**: 测试基本功能
4. ✅ **完成**: 开始使用

**总时间**: ~20 分钟

---

### 路径 2: 1Panel 部署（推荐）

1. ⏱️ **3 分钟**: 准备 Bot Token 和 Telegram ID
2. ⏱️ **5 分钟**: 阅读 [1PANEL-QUICK.md](1PANEL-QUICK.md)
3. ⏱️ **10 分钟**: 在 1Panel 上传和部署
4. ⏱️ **5 分钟**: 配置反向代理和 HTTPS
5. ✅ **完成**: 生产环境就绪

**总时间**: ~25 分钟

---

### 路径 3: 深度学习（开发者）

1. ⏱️ **15 分钟**: 完整阅读 [README.md](README.md)
2. ⏱️ **30 分钟**: 学习 [DEPLOY.md](DEPLOY.md)
3. ⏱️ **20 分钟**: 阅读 [API.md](API.md)
4. ⏱️ **15 分钟**: 查看 [PROJECT-SUMMARY.md](PROJECT-SUMMARY.md)
5. ⏱️ **20 分钟**: 研究源代码
6. ✅ **完成**: 可以进行二次开发

**总时间**: ~100 分钟

---

## 💡 常见问题快速索引

| 问题 | 查看 | 位置 |
|------|------|------|
| 如何获取 Bot Token？ | QUICKSTART.md | 前置准备 |
| 如何配置环境变量？ | QUICKSTART.md | 配置步骤 |
| 如何在 1Panel 部署？ | 1PANEL-QUICK.md | 全文 |
| Bot 收不到消息？ | QUICKSTART.md | 故障排查 |
| 如何备份数据库？ | MAINTENANCE.md | 数据库管理 |
| 如何批量添加关键词？ | MAINTENANCE.md | 维护脚本 |
| API 如何认证？ | API.md | 认证接口 |
| 如何优化性能？ | MAINTENANCE.md | 性能优化 |
| 如何配置 HTTPS？ | DEPLOY.md | 安全建议 |
| 数据库表结构？ | PROJECT-SUMMARY.md | 数据库设计 |

---

## 📞 获取帮助

1. **查看文档**: 先查看对应文档
2. **运行诊断**: `./monitor.sh check`
3. **查看日志**: `docker logs tg-contact-bot -f`
4. **数据库工具**: `./db-manager.sh`
5. **检查配置**: `cat .env`

---

## 📈 项目数据

- **总文件数**: 34 个
- **代码行数**: 822 行 Python
- **文档数量**: 8 份
- **脚本工具**: 6 个
- **数据库表**: 4 个
- **API 接口**: 8 个
- **前端页面**: 6 个

---

## 🎯 推荐阅读顺序

### 首次使用
1. README.md（了解项目）
2. QUICKSTART.md（快速开始）
3. 1PANEL-QUICK.md（部署）

### 日常维护
1. MAINTENANCE.md（维护指南）
2. 运行 `./monitor.sh` 和 `./db-manager.sh`

### 二次开发
1. PROJECT-SUMMARY.md（项目架构）
2. API.md（接口文档）
3. 阅读源代码

---

<div align="center">

**📚 选择一份文档，开始你的 TG Bot 之旅吧！**

Made with ❤️ by Claude Code

</div>
