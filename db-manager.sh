#!/bin/bash

# TG Contact Bot - 数据库管理工具
# 用于数据库备份、恢复、清理、导出等操作

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DB_FILE="$SCRIPT_DIR/data/bot.db"
BACKUP_DIR="$SCRIPT_DIR/backups"

# 颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 检查 sqlite3
check_sqlite3() {
    if ! command -v sqlite3 &> /dev/null; then
        echo -e "${RED}❌ 未安装 sqlite3${NC}"
        echo "安装命令："
        echo "  CentOS/RHEL: yum install sqlite"
        echo "  Ubuntu/Debian: apt install sqlite3"
        exit 1
    fi
}

# 备份数据库
backup_db() {
    echo -e "${BLUE}📦 备份数据库...${NC}"

    if [ ! -f "$DB_FILE" ]; then
        echo -e "${RED}❌ 数据库文件不存在: $DB_FILE${NC}"
        exit 1
    fi

    mkdir -p "$BACKUP_DIR"
    timestamp=$(date +%Y%m%d_%H%M%S)
    backup_file="$BACKUP_DIR/bot_${timestamp}.db"

    # 使用 SQLite 的备份命令（确保数据一致性）
    sqlite3 "$DB_FILE" ".backup '$backup_file'"

    if [ $? -eq 0 ]; then
        # 压缩备份
        gzip "$backup_file"
        backup_size=$(du -h "${backup_file}.gz" | awk '{print $1}')

        echo -e "${GREEN}✅ 备份成功: ${backup_file}.gz${NC}"
        echo -e "备份大小: $backup_size"
    else
        echo -e "${RED}❌ 备份失败${NC}"
        exit 1
    fi
}

# 恢复数据库
restore_db() {
    echo -e "${BLUE}📥 恢复数据库...${NC}"

    # 列出可用备份
    echo "可用的备份文件："
    ls -lh "$BACKUP_DIR"/*.db.gz 2>/dev/null | awk '{print $9, $5}' | nl

    read -p "选择要恢复的备份文件编号: " backup_num

    if [ -z "$backup_num" ]; then
        echo "取消恢复"
        exit 0
    fi

    backup_file=$(ls "$BACKUP_DIR"/*.db.gz 2>/dev/null | sed -n "${backup_num}p")

    if [ ! -f "$backup_file" ]; then
        echo -e "${RED}❌ 备份文件不存在${NC}"
        exit 1
    fi

    echo -e "${YELLOW}⚠️  警告: 恢复将覆盖当前数据库！${NC}"
    read -p "确认恢复？(yes/no): " confirm

    if [ "$confirm" != "yes" ]; then
        echo "取消恢复"
        exit 0
    fi

    # 备份当前数据库
    echo "备份当前数据库..."
    cp "$DB_FILE" "${DB_FILE}.before_restore"

    # 解压并恢复
    echo "恢复中..."
    gunzip -c "$backup_file" > "$DB_FILE"

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ 恢复成功${NC}"
        echo "旧数据库已保存为: ${DB_FILE}.before_restore"
    else
        echo -e "${RED}❌ 恢复失败${NC}"
        # 恢复原数据库
        mv "${DB_FILE}.before_restore" "$DB_FILE"
    fi
}

# 导出数据
export_data() {
    echo -e "${BLUE}📤 导出数据...${NC}"

    if [ ! -f "$DB_FILE" ]; then
        echo -e "${RED}❌ 数据库文件不存在${NC}"
        exit 1
    fi

    timestamp=$(date +%Y%m%d_%H%M%S)
    export_dir="$SCRIPT_DIR/exports/$timestamp"
    mkdir -p "$export_dir"

    echo "导出选项："
    echo "  1) 导出所有用户"
    echo "  2) 导出所有消息"
    echo "  3) 导出拦截记录"
    echo "  4) 导出关键词"
    echo "  5) 导出全部数据"
    read -p "选择 [1-5]: " export_choice

    case $export_choice in
        1)
            sqlite3 -header -csv "$DB_FILE" "SELECT * FROM users;" > "$export_dir/users.csv"
            echo -e "${GREEN}✅ 用户数据已导出: $export_dir/users.csv${NC}"
            ;;
        2)
            sqlite3 -header -csv "$DB_FILE" "SELECT * FROM messages;" > "$export_dir/messages.csv"
            echo -e "${GREEN}✅ 消息数据已导出: $export_dir/messages.csv${NC}"
            ;;
        3)
            sqlite3 -header -csv "$DB_FILE" "SELECT * FROM messages WHERE is_filtered=1;" > "$export_dir/filtered.csv"
            echo -e "${GREEN}✅ 拦截记录已导出: $export_dir/filtered.csv${NC}"
            ;;
        4)
            sqlite3 -header -csv "$DB_FILE" "SELECT * FROM keywords;" > "$export_dir/keywords.csv"
            echo -e "${GREEN}✅ 关键词已导出: $export_dir/keywords.csv${NC}"
            ;;
        5)
            sqlite3 -header -csv "$DB_FILE" "SELECT * FROM users;" > "$export_dir/users.csv"
            sqlite3 -header -csv "$DB_FILE" "SELECT * FROM messages;" > "$export_dir/messages.csv"
            sqlite3 -header -csv "$DB_FILE" "SELECT * FROM keywords;" > "$export_dir/keywords.csv"
            sqlite3 -header -csv "$DB_FILE" "SELECT * FROM sessions;" > "$export_dir/sessions.csv"
            echo -e "${GREEN}✅ 全部数据已导出到: $export_dir/${NC}"
            ;;
        *)
            echo "无效选择"
            exit 1
            ;;
    esac

    # 打包
    tar -czf "$export_dir.tar.gz" -C "$SCRIPT_DIR/exports" "$timestamp"
    rm -rf "$export_dir"
    echo -e "${GREEN}✅ 数据已打包: ${export_dir}.tar.gz${NC}"
}

# 清理数据
cleanup_data() {
    echo -e "${BLUE}🧹 清理数据...${NC}"

    if [ ! -f "$DB_FILE" ]; then
        echo -e "${RED}❌ 数据库文件不存在${NC}"
        exit 1
    fi

    echo "清理选项："
    echo "  1) 清理旧消息（保留最近 30 天）"
    echo "  2) 清理拦截记录（保留最近 7 天）"
    echo "  3) 清理被拉黑的用户消息"
    echo "  4) 优化数据库（回收空间）"
    read -p "选择 [1-4]: " cleanup_choice

    case $cleanup_choice in
        1)
            count=$(sqlite3 "$DB_FILE" "SELECT COUNT(*) FROM messages WHERE created_at < datetime('now', '-30 days');")
            echo "将删除 $count 条旧消息"
            read -p "确认？(y/n): " confirm
            if [ "$confirm" = "y" ]; then
                sqlite3 "$DB_FILE" "DELETE FROM messages WHERE created_at < datetime('now', '-30 days');"
                echo -e "${GREEN}✅ 已清理 $count 条旧消息${NC}"
            fi
            ;;
        2)
            count=$(sqlite3 "$DB_FILE" "SELECT COUNT(*) FROM messages WHERE is_filtered=1 AND created_at < datetime('now', '-7 days');")
            echo "将删除 $count 条拦截记录"
            read -p "确认？(y/n): " confirm
            if [ "$confirm" = "y" ]; then
                sqlite3 "$DB_FILE" "DELETE FROM messages WHERE is_filtered=1 AND created_at < datetime('now', '-7 days');"
                echo -e "${GREEN}✅ 已清理 $count 条拦截记录${NC}"
            fi
            ;;
        3)
            count=$(sqlite3 "$DB_FILE" "SELECT COUNT(*) FROM messages WHERE user_telegram_id IN (SELECT telegram_id FROM users WHERE is_blocked=1);")
            echo "将删除 $count 条被拉黑用户的消息"
            read -p "确认？(y/n): " confirm
            if [ "$confirm" = "y" ]; then
                sqlite3 "$DB_FILE" "DELETE FROM messages WHERE user_telegram_id IN (SELECT telegram_id FROM users WHERE is_blocked=1);"
                echo -e "${GREEN}✅ 已清理 $count 条消息${NC}"
            fi
            ;;
        4)
            echo "优化数据库中..."
            sqlite3 "$DB_FILE" "VACUUM;"
            echo -e "${GREEN}✅ 数据库已优化${NC}"
            ;;
        *)
            echo "无效选择"
            exit 1
            ;;
    esac
}

# 查看统计
show_stats() {
    echo -e "${BLUE}📊 数据库统计${NC}"
    echo ""

    if [ ! -f "$DB_FILE" ]; then
        echo -e "${RED}❌ 数据库文件不存在${NC}"
        exit 1
    fi

    # 数据库大小
    db_size=$(du -h "$DB_FILE" | awk '{print $1}')
    echo "数据库大小: $db_size"
    echo ""

    # 用户统计
    total_users=$(sqlite3 "$DB_FILE" "SELECT COUNT(*) FROM users;")
    blocked_users=$(sqlite3 "$DB_FILE" "SELECT COUNT(*) FROM users WHERE is_blocked=1;")
    echo "总用户数: $total_users"
    echo "被拉黑用户: $blocked_users"
    echo ""

    # 消息统计
    total_messages=$(sqlite3 "$DB_FILE" "SELECT COUNT(*) FROM messages;")
    filtered_messages=$(sqlite3 "$DB_FILE" "SELECT COUNT(*) FROM messages WHERE is_filtered=1;")
    admin_messages=$(sqlite3 "$DB_FILE" "SELECT COUNT(*) FROM messages WHERE is_from_admin=1;")
    echo "总消息数: $total_messages"
    echo "拦截消息数: $filtered_messages"
    echo "管理员消息数: $admin_messages"

    if [ "$total_messages" -gt 0 ]; then
        filter_rate=$(echo "scale=2; $filtered_messages * 100 / $total_messages" | bc)
        echo "拦截率: ${filter_rate}%"
    fi
    echo ""

    # 关键词统计
    total_keywords=$(sqlite3 "$DB_FILE" "SELECT COUNT(*) FROM keywords;")
    active_keywords=$(sqlite3 "$DB_FILE" "SELECT COUNT(*) FROM keywords WHERE is_active=1;")
    echo "总关键词数: $total_keywords"
    echo "活跃关键词数: $active_keywords"
    echo ""

    # 热门关键词
    echo "命中次数 TOP 5 关键词:"
    sqlite3 "$DB_FILE" "SELECT keyword, hit_count FROM keywords ORDER BY hit_count DESC LIMIT 5;" | \
    while IFS='|' read -r keyword count; do
        echo "  $keyword: $count 次"
    done
    echo ""

    # 活跃用户 TOP 5
    echo "消息数 TOP 5 用户:"
    sqlite3 "$DB_FILE" "SELECT u.username, u.first_name, COUNT(m.id) as msg_count
                        FROM users u
                        LEFT JOIN messages m ON u.telegram_id = m.user_telegram_id
                        GROUP BY u.telegram_id
                        ORDER BY msg_count DESC
                        LIMIT 5;" | \
    while IFS='|' read -r username firstname count; do
        echo "  ${firstname} (@${username}): $count 条"
    done
}

# 检查数据库完整性
check_integrity() {
    echo -e "${BLUE}🔍 检查数据库完整性...${NC}"

    if [ ! -f "$DB_FILE" ]; then
        echo -e "${RED}❌ 数据库文件不存在${NC}"
        exit 1
    fi

    result=$(sqlite3 "$DB_FILE" "PRAGMA integrity_check;")

    if [ "$result" = "ok" ]; then
        echo -e "${GREEN}✅ 数据库完整性检查通过${NC}"
    else
        echo -e "${RED}❌ 数据库完整性检查失败！${NC}"
        echo "$result"
    fi
}

# 主菜单
show_menu() {
    echo ""
    echo "======================================"
    echo "  TG Contact Bot - 数据库管理工具"
    echo "======================================"
    echo ""
    echo "  1) 备份数据库"
    echo "  2) 恢复数据库"
    echo "  3) 导出数据"
    echo "  4) 清理数据"
    echo "  5) 查看统计"
    echo "  6) 检查完整性"
    echo "  0) 退出"
    echo ""
    read -p "请选择 [0-6]: " choice

    case $choice in
        1) backup_db ;;
        2) restore_db ;;
        3) export_data ;;
        4) cleanup_data ;;
        5) show_stats ;;
        6) check_integrity ;;
        0) exit 0 ;;
        *) echo "无效选择" ;;
    esac
}

# 主函数
main() {
    check_sqlite3

    if [ -z "$1" ]; then
        # 交互式菜单
        while true; do
            show_menu
        done
    else
        # 命令行模式
        case "$1" in
            backup) backup_db ;;
            restore) restore_db ;;
            export) export_data ;;
            cleanup) cleanup_data ;;
            stats) show_stats ;;
            check) check_integrity ;;
            *)
                echo "用法: $0 {backup|restore|export|cleanup|stats|check}"
                exit 1
                ;;
        esac
    fi
}

main "$@"
