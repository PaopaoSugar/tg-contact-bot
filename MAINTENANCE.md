# TG Contact Bot - 维护和优化指南

## 📋 定期维护任务

### 每日维护
- ✅ 检查容器状态
- ✅ 查看错误日志
- ✅ 备份数据库
- ✅ 清理 Docker 日志

### 每周维护
- ✅ 清理旧消息记录
- ✅ 优化数据库
- ✅ 检查磁盘空间
- ✅ 更新关键词库

### 每月维护
- ✅ 审查拦截记录
- ✅ 分析用户行为
- ✅ 测试备份恢复
- ✅ 更新系统组件

---

## 🛠️ 维护脚本使用

### 1. 监控脚本 (monitor.sh)

**功能**: 自动监控服务状态、备份数据、清理日志

```bash
# 赋予执行权限
chmod +x monitor.sh

# 检查服务状态
./monitor.sh check

# 手动重启服务
./monitor.sh restart

# 备份数据库
./monitor.sh backup

# 清理日志
./monitor.sh cleanup

# 自动维护（用于定时任务）
./monitor.sh auto
```

**配置定时任务（推荐）**:

1Panel 方式：
```
1Panel → 计划任务 → 添加任务
名称: TG Bot 自动维护
类型: Shell 脚本
执行周期: 0 * * * * (每小时)
脚本内容: /opt/tg-contact-bot/monitor.sh auto
```

命令行方式：
```bash
# 编辑 crontab
crontab -e

# 添加以下行（每小时执行一次）
0 * * * * /opt/tg-contact-bot/monitor.sh auto

# 或每天凌晨 2 点执行
0 2 * * * /opt/tg-contact-bot/monitor.sh auto
```

---

### 2. 数据库管理工具 (db-manager.sh)

**功能**: 数据库备份、恢复、导出、清理、统计

```bash
# 赋予执行权限
chmod +x db-manager.sh

# 交互式菜单（推荐）
./db-manager.sh

# 命令行模式
./db-manager.sh backup    # 备份数据库
./db-manager.sh restore   # 恢复数据库
./db-manager.sh export    # 导出数据
./db-manager.sh cleanup   # 清理数据
./db-manager.sh stats     # 查看统计
./db-manager.sh check     # 检查完整性
```

**常用操作**:

1. **每日自动备份**:
```bash
# 添加到 crontab（每天凌晨 3 点）
0 3 * * * /opt/tg-contact-bot/db-manager.sh backup
```

2. **查看数据统计**:
```bash
./db-manager.sh stats
```

3. **清理旧数据**（每月执行）:
```bash
./db-manager.sh cleanup
# 选择: 1) 清理旧消息（保留最近 30 天）
```

4. **导出数据**:
```bash
./db-manager.sh export
# 选择需要导出的数据类型
```

---

### 3. 关键词批量导入 (import-keywords.sh)

**功能**: 批量导入过滤关键词

```bash
# 赋予执行权限
chmod +x import-keywords.sh

# 使用默认模板
./import-keywords.sh

# 使用自定义文件
./import-keywords.sh my-keywords.txt
```

**创建自定义关键词文件**:
```bash
# 创建文件
cat > my-keywords.txt << 'EOF'
# 这是注释
广告
推广
加我微信
EOF

# 导入
./import-keywords.sh my-keywords.txt
```

---

## 📊 性能优化

### 1. 数据库优化

**定期执行 VACUUM**（回收空间）:
```bash
# 使用 db-manager.sh
./db-manager.sh
# 选择: 4) 清理数据 → 4) 优化数据库

# 或直接执行
sqlite3 data/bot.db "VACUUM;"
```

**添加索引**（如果数据量大）:
```bash
sqlite3 data/bot.db << 'EOF'
CREATE INDEX IF NOT EXISTS idx_messages_user ON messages(user_telegram_id);
CREATE INDEX IF NOT EXISTS idx_messages_created ON messages(created_at);
CREATE INDEX IF NOT EXISTS idx_messages_filtered ON messages(is_filtered);
EOF
```

### 2. Docker 优化

**限制容器资源**（避免占用过多资源）:

编辑 `docker-compose.yml`:
```yaml
services:
  tg-bot:
    # ... 其他配置 ...
    deploy:
      resources:
        limits:
          cpus: '1.0'
          memory: 512M
        reservations:
          cpus: '0.5'
          memory: 256M
```

**清理未使用的镜像**:
```bash
docker system prune -a --volumes
```

### 3. 日志管理

**限制日志大小**:

编辑 `docker-compose.yml`:
```yaml
services:
  tg-bot:
    # ... 其他配置 ...
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
```

**手动清理日志**:
```bash
./monitor.sh cleanup
```

---

## 🔒 安全加固

### 1. 定期更新密码

```bash
# 编辑 .env
nano .env

# 修改 WEB_PASSWORD 和 SECRET_KEY
# 重启服务
docker-compose restart
```

### 2. 配置 HTTPS

**使用 1Panel 反向代理**:
```
1Panel → 网站 → 创建网站 → 反向代理
域名: bot.yourdomain.com
代理地址: http://127.0.0.1:5000
SSL: Let's Encrypt (自动申请)
```

### 3. 防火墙配置

只允许特定 IP 访问（可选）:
```bash
# 仅允许特定 IP
iptables -A INPUT -p tcp --dport 5000 -s 你的IP -j ACCEPT
iptables -A INPUT -p tcp --dport 5000 -j DROP

# 或使用 1Panel 防火墙规则
```

### 4. 定期检查日志

```bash
# 查看最近的访问
docker logs tg-contact-bot --tail 100

# 查找可疑活动
docker logs tg-contact-bot | grep -i "error\|failed\|unauthorized"
```

---

## 📈 监控告警

### 1. 磁盘空间监控

```bash
# 检查磁盘使用
df -h /opt/tg-contact-bot

# 设置告警（80% 时警告）
# monitor.sh 已内置此功能
```

### 2. 服务可用性监控

**使用 Uptime Kuma**（推荐）:
- 1Panel 应用商店安装 Uptime Kuma
- 添加监控：http://localhost:5000
- 配置告警（邮件/Telegram）

**简单监控脚本**:
```bash
# 检查服务是否响应
curl -f http://localhost:5000 > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "服务异常！" | mail -s "TG Bot Alert" your@email.com
fi
```

### 3. 错误日志监控

```bash
# 每小时检查错误日志
# 添加到 crontab
0 * * * * docker logs tg-contact-bot --since 1h | grep -i error && echo "发现错误日志"
```

---

## 🔄 更新和升级

### 1. 更新代码

```bash
cd /opt/tg-contact-bot

# 备份数据
./db-manager.sh backup

# 停止服务
docker-compose down

# 更新代码（如果使用 git）
git pull

# 重新构建
docker-compose up -d --build
```

### 2. 更新 Python 依赖

编辑 `requirements.txt`，然后：
```bash
docker-compose down
docker-compose up -d --build
```

### 3. 数据库迁移（如果有表结构变更）

```bash
# 1. 备份数据库
./db-manager.sh backup

# 2. 执行迁移 SQL
sqlite3 data/bot.db < migration.sql

# 3. 检查完整性
./db-manager.sh check
```

---

## 🚨 故障处理

### 问题 1: 容器无法启动

**排查步骤**:
```bash
# 1. 查看详细日志
docker logs tg-contact-bot -f

# 2. 检查配置文件
cat .env

# 3. 检查端口占用
netstat -tulpn | grep 5000

# 4. 重启容器
docker-compose restart

# 5. 重新构建
docker-compose up -d --build --force-recreate
```

### 问题 2: Bot 不响应

**排查步骤**:
```bash
# 1. 检查 Bot Token
grep BOT_TOKEN .env

# 2. 检查容器日志
docker logs tg-contact-bot | grep -i "error\|bot"

# 3. 测试网络连接
docker exec -it tg-contact-bot curl https://api.telegram.org

# 4. 重启 Bot
docker-compose restart
```

### 问题 3: 数据库锁定

```bash
# 1. 停止容器
docker-compose down

# 2. 检查并修复数据库
sqlite3 data/bot.db "PRAGMA integrity_check;"

# 3. 如果损坏，从备份恢复
./db-manager.sh restore

# 4. 重启
docker-compose up -d
```

### 问题 4: 内存占用过高

```bash
# 1. 查看资源使用
docker stats tg-contact-bot

# 2. 清理数据
./db-manager.sh cleanup

# 3. 优化数据库
sqlite3 data/bot.db "VACUUM;"

# 4. 重启容器
docker-compose restart
```

---

## 📚 维护检查清单

### 每日检查 ✅
- [ ] 容器是否正常运行
- [ ] 错误日志是否有异常
- [ ] Web 后台是否可访问
- [ ] Bot 是否正常响应

### 每周检查 ✅
- [ ] 数据库大小
- [ ] 磁盘空间使用
- [ ] 备份是否正常
- [ ] 关键词命中率

### 每月检查 ✅
- [ ] 清理旧数据
- [ ] 优化数据库
- [ ] 测试备份恢复
- [ ] 更新依赖包
- [ ] 安全审计

---

## 💡 最佳实践

1. **定期备份**: 每天自动备份，保留至少 7 天
2. **监控告警**: 配置服务监控和告警通知
3. **日志管理**: 限制日志大小，定期清理
4. **安全更新**: 及时更新系统和依赖
5. **性能优化**: 定期清理数据，优化数据库
6. **测试恢复**: 定期测试备份恢复流程
7. **文档更新**: 记录所有配置变更

---

## 📞 技术支持

遇到问题？
1. 查看日志: `docker logs tg-contact-bot -f`
2. 运行诊断: `./monitor.sh check`
3. 查看文档: `README.md` 和 `DEPLOY.md`
4. 数据库工具: `./db-manager.sh`

---

**定期维护能确保系统稳定运行！**
