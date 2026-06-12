#!/bin/bash

# TG Contact Bot - 监控和维护脚本
# 定期执行检查服务状态、清理日志、备份数据

# 配置
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$SCRIPT_DIR/backups"
LOG_FILE="$SCRIPT_DIR/monitor.log"
MAX_BACKUPS=7  # 保留最近7天的备份

# 颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 日志函数
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# 检查容器状态
check_container() {
    log "检查容器状态..."

    if docker ps | grep -q tg-contact-bot; then
        log "${GREEN}✅ 容器运行正常${NC}"

        # 检查内存使用
        mem_usage=$(docker stats tg-contact-bot --no-stream --format "{{.MemPerc}}" 2>/dev/null)
        log "内存使用: $mem_usage"

        # 检查 CPU 使用
        cpu_usage=$(docker stats tg-contact-bot --no-stream --format "{{.CPUPerc}}" 2>/dev/null)
        log "CPU 使用: $cpu_usage"

        return 0
    else
        log "${RED}❌ 容器未运行${NC}"
        return 1
    fi
}

# 自动重启容器
restart_container() {
    log "${YELLOW}尝试重启容器...${NC}"

    cd "$SCRIPT_DIR" || exit 1
    docker-compose restart

    sleep 10

    if check_container; then
        log "${GREEN}✅ 容器重启成功${NC}"

        # 发送通知到 Telegram（如果配置了）
        send_alert "⚠️ TG Bot 容器已自动重启"
    else
        log "${RED}❌ 容器重启失败${NC}"
        send_alert "🚨 TG Bot 容器重启失败，请检查！"
    fi
}

# 备份数据库
backup_database() {
    log "开始备份数据库..."

    # 创建备份目录
    mkdir -p "$BACKUP_DIR"

    # 备份文件名
    backup_file="$BACKUP_DIR/bot_$(date +%Y%m%d_%H%M%S).db"

    # 复制数据库
    if [ -f "$SCRIPT_DIR/data/bot.db" ]; then
        cp "$SCRIPT_DIR/data/bot.db" "$backup_file"

        # 压缩备份
        gzip "$backup_file"

        log "${GREEN}✅ 数据库备份完成: ${backup_file}.gz${NC}"

        # 清理旧备份
        cleanup_old_backups
    else
        log "${RED}❌ 数据库文件不存在${NC}"
    fi
}

# 清理旧备份
cleanup_old_backups() {
    log "清理旧备份..."

    # 删除超过 MAX_BACKUPS 天的备份
    find "$BACKUP_DIR" -name "bot_*.db.gz" -mtime +$MAX_BACKUPS -delete

    remaining=$(find "$BACKUP_DIR" -name "bot_*.db.gz" | wc -l)
    log "保留备份数: $remaining"
}

# 检查磁盘空间
check_disk_space() {
    log "检查磁盘空间..."

    usage=$(df "$SCRIPT_DIR" | tail -1 | awk '{print $5}' | sed 's/%//')

    log "磁盘使用率: ${usage}%"

    if [ "$usage" -gt 80 ]; then
        log "${RED}⚠️  磁盘空间不足 (${usage}%)${NC}"
        send_alert "⚠️ TG Bot 服务器磁盘空间不足: ${usage}%"
    fi
}

# 清理 Docker 日志
cleanup_docker_logs() {
    log "清理 Docker 日志..."

    # 截断容器日志（保留最后 1000 行）
    docker_log=$(docker inspect --format='{{.LogPath}}' tg-contact-bot 2>/dev/null)

    if [ -f "$docker_log" ]; then
        log_size=$(du -h "$docker_log" | awk '{print $1}')
        log "容器日志大小: $log_size"

        # 如果日志大于 100MB，截断
        if [ $(stat -f%z "$docker_log" 2>/dev/null || stat -c%s "$docker_log" 2>/dev/null) -gt 104857600 ]; then
            tail -n 1000 "$docker_log" > "$docker_log.tmp"
            mv "$docker_log.tmp" "$docker_log"
            log "${GREEN}✅ Docker 日志已清理${NC}"
        fi
    fi
}

# 检查数据库健康
check_database_health() {
    log "检查数据库健康..."

    if [ ! -f "$SCRIPT_DIR/data/bot.db" ]; then
        log "${RED}❌ 数据库文件不存在${NC}"
        return 1
    fi

    # 检查数据库大小
    db_size=$(du -h "$SCRIPT_DIR/data/bot.db" | awk '{print $1}')
    log "数据库大小: $db_size"

    # 检查数据库完整性（需要 sqlite3）
    if command -v sqlite3 &> /dev/null; then
        result=$(sqlite3 "$SCRIPT_DIR/data/bot.db" "PRAGMA integrity_check;" 2>&1)
        if [ "$result" = "ok" ]; then
            log "${GREEN}✅ 数据库完整性检查通过${NC}"
        else
            log "${RED}❌ 数据库完整性检查失败${NC}"
            send_alert "🚨 TG Bot 数据库损坏！"
        fi
    fi
}

# 统计信息
show_statistics() {
    log "生成统计信息..."

    if command -v sqlite3 &> /dev/null && [ -f "$SCRIPT_DIR/data/bot.db" ]; then
        total_users=$(sqlite3 "$SCRIPT_DIR/data/bot.db" "SELECT COUNT(*) FROM users;" 2>/dev/null)
        total_messages=$(sqlite3 "$SCRIPT_DIR/data/bot.db" "SELECT COUNT(*) FROM messages;" 2>/dev/null)
        filtered_messages=$(sqlite3 "$SCRIPT_DIR/data/bot.db" "SELECT COUNT(*) FROM messages WHERE is_filtered=1;" 2>/dev/null)

        log "总用户数: $total_users"
        log "总消息数: $total_messages"
        log "拦截消息数: $filtered_messages"

        if [ "$total_messages" -gt 0 ]; then
            filter_rate=$(echo "scale=2; $filtered_messages * 100 / $total_messages" | bc)
            log "拦截率: ${filter_rate}%"
        fi
    fi
}

# 发送 Telegram 告警
send_alert() {
    message="$1"

    # 从 .env 读取配置
    if [ -f "$SCRIPT_DIR/.env" ]; then
        source "$SCRIPT_DIR/.env"

        if [ -n "$BOT_TOKEN" ] && [ -n "$ADMIN_IDS" ]; then
            # 发送给第一个管理员
            admin_id=$(echo "$ADMIN_IDS" | cut -d',' -f1)

            curl -s -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
                -d "chat_id=${admin_id}" \
                -d "text=${message}" \
                -d "parse_mode=HTML" \
                > /dev/null 2>&1
        fi
    fi
}

# 生成健康报告
generate_health_report() {
    log "======================================"
    log "TG Contact Bot - 健康报告"
    log "======================================"

    check_container
    check_disk_space
    check_database_health
    show_statistics

    log "======================================"
    log "检查完成"
    log "======================================"
}

# 主函数
main() {
    case "$1" in
        check)
            # 检查状态
            generate_health_report
            ;;
        restart)
            # 重启服务
            restart_container
            ;;
        backup)
            # 备份数据库
            backup_database
            ;;
        cleanup)
            # 清理日志
            cleanup_docker_logs
            cleanup_old_backups
            ;;
        auto)
            # 自动维护（定时任务用）
            log "====== 自动维护开始 ======"

            # 检查容器状态
            if ! check_container; then
                restart_container
            fi

            # 每天备份一次
            hour=$(date +%H)
            if [ "$hour" = "02" ]; then
                backup_database
            fi

            # 检查磁盘空间
            check_disk_space

            # 清理日志
            cleanup_docker_logs

            log "====== 自动维护完成 ======"
            ;;
        *)
            # 显示用法
            echo "TG Contact Bot - 监控和维护脚本"
            echo ""
            echo "用法: $0 {check|restart|backup|cleanup|auto}"
            echo ""
            echo "命令："
            echo "  check    - 检查服务状态和生成健康报告"
            echo "  restart  - 重启容器"
            echo "  backup   - 备份数据库"
            echo "  cleanup  - 清理日志和旧备份"
            echo "  auto     - 自动维护（用于定时任务）"
            echo ""
            echo "示例："
            echo "  $0 check        # 检查状态"
            echo "  $0 backup       # 手动备份"
            echo ""
            echo "定时任务配置（每小时执行）："
            echo "  0 * * * * $SCRIPT_DIR/monitor.sh auto"
            exit 1
            ;;
    esac
}

# 执行主函数
main "$@"
