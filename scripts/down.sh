#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cd "$PROJECT_DIR"

echo "正在停止 Docker Compose 服务..."
docker compose down

echo
echo "服务已停止，MySQL 数据卷已保留。"
