#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cd "$PROJECT_DIR"

echo "正在启动 Docker Compose 服务..."
docker compose up -d

echo
echo "当前服务状态："
docker compose ps
