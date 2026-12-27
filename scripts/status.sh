#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cd "$PROJECT_DIR"

echo "===== Docker Compose 服务状态 ====="
docker compose ps

echo
echo "===== MySQL 健康状态 ====="
docker inspect \
  --format='{{.State.Health.Status}}' \
  web-mysql 2>/dev/null || echo "MySQL 容器不存在或尚未启动"

echo
echo "===== 网页 HTTP 状态 ====="
if curl -fsS -o /dev/null http://127.0.0.1:8080/; then
    echo "HTTP 访问正常"
else
    echo "HTTP 访问异常，请检查服务"
fi
