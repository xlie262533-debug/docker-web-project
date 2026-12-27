#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="$PROJECT_DIR/backups"

cd "$PROJECT_DIR"

umask 077
mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"

BACKUP_FILE="$BACKUP_DIR/db_$(date +%Y%m%d_%H%M%S).sql"

echo "===== 检查 MySQL 容器 ====="

if ! docker compose ps --services --filter status=running | grep -qx mysql; then
    echo "错误：MySQL 服务未运行，无法备份。" >&2
    exit 1
fi

echo "===== 开始备份数据库 ====="

if docker compose exec -T mysql sh -c \
    'export MYSQL_PWD="$MYSQL_ROOT_PASSWORD"; exec mysqldump -uroot "$MYSQL_DATABASE"' \
    > "$BACKUP_FILE"; then

    if [ -s "$BACKUP_FILE" ]; then
        chmod 600 "$BACKUP_FILE"
        echo "备份成功：$BACKUP_FILE"
        echo "文件大小：$(du -h "$BACKUP_FILE" | cut -f1)"
    else
        rm -f "$BACKUP_FILE"
        echo "错误：备份文件为空。" >&2
        exit 1
    fi
else
    rm -f "$BACKUP_FILE"
    echo "错误：数据库备份失败。" >&2
    exit 1
fi
