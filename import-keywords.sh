#!/bin/bash

# TG Contact Bot - 关键词批量导入工具

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DB_FILE="$SCRIPT_DIR/data/bot.db"
TEMPLATE_FILE="$SCRIPT_DIR/keywords-template.txt"

# 颜色
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 检查数据库
if [ ! -f "$DB_FILE" ]; then
    echo -e "${RED}❌ 数据库文件不存在，请先启动 Bot${NC}"
    exit 1
fi

# 检查 sqlite3
if ! command -v sqlite3 &> /dev/null; then
    echo -e "${RED}❌ 未安装 sqlite3${NC}"
    echo "安装命令："
    echo "  CentOS/RHEL: yum install sqlite"
    echo "  Ubuntu/Debian: apt install sqlite3"
    exit 1
fi

# 选择导入文件
if [ -z "$1" ]; then
    if [ -f "$TEMPLATE_FILE" ]; then
        echo -e "${YELLOW}使用默认模板文件: $TEMPLATE_FILE${NC}"
        import_file="$TEMPLATE_FILE"
    else
        echo "用法: $0 <关键词文件>"
        echo "或创建 keywords-template.txt 文件"
        exit 1
    fi
else
    import_file="$1"
fi

# 检查文件
if [ ! -f "$import_file" ]; then
    echo -e "${RED}❌ 文件不存在: $import_file${NC}"
    exit 1
fi

echo -e "${GREEN}开始导入关键词...${NC}"
echo ""

# 统计
total=0
success=0
duplicate=0
skip=0

# 逐行读取
while IFS= read -r line; do
    # 去除首尾空格
    keyword=$(echo "$line" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

    # 跳过空行和注释
    if [ -z "$keyword" ] || [[ "$keyword" =~ ^# ]]; then
        ((skip++))
        continue
    fi

    ((total++))

    # 检查是否已存在
    exists=$(sqlite3 "$DB_FILE" "SELECT COUNT(*) FROM keywords WHERE keyword='$keyword';")

    if [ "$exists" -gt 0 ]; then
        echo -e "${YELLOW}⚠️  已存在: $keyword${NC}"
        ((duplicate++))
    else
        # 插入数据库
        sqlite3 "$DB_FILE" "INSERT INTO keywords (keyword, is_active, hit_count, created_at, updated_at) VALUES ('$keyword', 1, 0, datetime('now'), datetime('now'));"

        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✅ 已添加: $keyword${NC}"
            ((success++))
        else
            echo -e "${RED}❌ 添加失败: $keyword${NC}"
        fi
    fi
done < "$import_file"

# 统计结果
echo ""
echo "======================================"
echo "导入完成"
echo "======================================"
echo "总行数: $((total + skip))"
echo "跳过行数: $skip (空行/注释)"
echo "处理关键词: $total"
echo "成功添加: $success"
echo "已存在跳过: $duplicate"
echo ""
echo -e "${GREEN}✅ 导入完成！${NC}"
