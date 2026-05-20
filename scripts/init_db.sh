#!/bin/bash
# scripts/init_db.sh - 初始化数据库脚本

set -e

DB_HOST=${DB_HOST:-localhost}
DB_PORT=${DB_PORT:-3306}
DB_USER=${DB_USER:-root}
DB_PASSWORD=${DB_PASSWORD:-}

echo "正在连接 MySQL (${DB_HOST}:${DB_PORT})..."

mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" ${DB_PASSWORD:+-p"$DB_PASSWORD"} < backend/db/init.sql

echo "✅ 数据库初始化完成！"
echo ""
echo "默认套餐数据："
mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" ${DB_PASSWORD:+-p"$DB_PASSWORD"} -D qualification_agent -e "SELECT code, name, price_monthly, monthly_limit FROM plan;"
