# Docker Compose 多容器 Web 部署项目

## 一、项目简介

本项目基于 Docker Compose 搭建多容器 Web 应用环境，实现 Nginx、PHP-FPM 和 MySQL 的容器化部署。

通过 Docker Compose 统一管理多个服务，实现服务启动、停止、重启、状态检查以及数据库备份。

本项目为个人学习实践项目，主要用于熟悉 Docker 多容器部署、容器网络、数据持久化和常见故障排查。

## 二、技术栈

- 操作系统：CentOS Stream 9
- 容器引擎：Docker Engine 29.10.2
- 容器编排：Docker Compose v5.8.1
- Web 服务：Nginx 1.27
- 应用运行环境：PHP 8.3-FPM
- 数据库：MySQL 8.0
- 脚本：Shell
- 版本管理：Git

## 三、项目架构

浏览器
  |
  | HTTP :8080
  v
Nginx
  |
  | FastCGI :9000
  v
PHP-FPM
  |
  | MySQL :3306
  v
MySQL

各服务通过 Docker Compose 创建的内部网络进行通信。

MySQL 使用 Docker 命名卷保存数据库数据，避免容器删除后数据丢失。

## 四、项目目录

    docker-web-project/
    ├── .env                  # 本地环境变量，不提交 Git
    ├── .env.example          # 环境变量模板
    ├── .gitignore            # Git 忽略规则
    ├── docker-compose.yml    # Compose 服务编排配置
    ├── nginx/
    │   └── default.conf      # Nginx 配置
    ├── php/
    │   ├── Dockerfile        # PHP 镜像构建文件
    │   └── index.php         # Web 应用页面
    ├── mysql/
    │   └── init.sql          # 数据库初始化 SQL
    ├── scripts/
    │   ├── up.sh             # 启动服务
    │   ├── down.sh           # 停止服务
    │   ├── restart.sh        # 重启服务
    │   ├── status.sh         # 检查服务状态
    │   └── backup.sh         # 数据库备份
    ├── backups/              # 数据库备份目录，不提交 Git
    └── README.md

## 五、部署步骤

### 1. 克隆项目

    git clone <项目仓库地址>
    cd docker-web-project

### 2. 配置环境变量

复制环境变量模板：

    cp .env.example .env

编辑 .env，设置自己的数据库密码：

    vi .env

注意：.env 包含数据库密码，不要提交到 Git 仓库。

### 3. 启动项目

    docker compose up -d --build

### 4. 检查容器状态

    docker compose ps

MySQL 容器应显示 healthy，Nginx 和 PHP 容器应正常运行。

### 5. 访问 Web 页面

浏览器访问：

    http://服务器IP:8080

如果在服务器本机测试：

    curl -I http://127.0.0.1:8080/

## 六、服务管理

项目提供 Shell 脚本，方便管理容器。

启动服务：

    ./scripts/up.sh

停止服务：

    ./scripts/down.sh

停止服务不会删除 MySQL 数据卷。

重启服务：

    ./scripts/restart.sh

检查服务状态：

    ./scripts/status.sh

## 七、数据库备份

执行备份脚本：

    ./scripts/backup.sh

备份文件保存在 backups/ 目录。

备份文件采用时间戳命名，例如：

    db_20261227_170921.sql

备份文件设置了较严格的文件权限，备份目录不会提交到 Git 仓库。

## 八、功能测试记录

| 测试项目 | 测试结果 |
|---|---|
| Docker Compose 配置检查 | 通过 |
| PHP PDO 扩展检查 | 通过 |
| Nginx 配置检查 | 通过 |
| MySQL 容器健康检查 | 通过 |
| Web 页面 HTTP 访问 | 通过 |
| PHP 写入 MySQL | 通过 |
| MySQL 数据读取 | 通过 |
| 容器重启后数据保留 | 通过 |
| 数据库备份 | 通过 |
| Shell 脚本语法检查 | 通过 |
| 服务状态检查脚本 | 通过 |

## 九、故障模拟与排查

### 1. 模拟 PHP 服务异常

停止 PHP 容器：

    docker compose stop php

检查容器状态：

    docker compose ps

### 2. 测试 Web 访问

    curl -i --max-time 10 http://127.0.0.1:8080/

停止 PHP 服务后，Web 请求无法正常完成，客户端等待超时。

### 3. 查看 Nginx 日志

    docker compose logs --tail=50 nginx

本次测试日志中观察到 HTTP 499。

499 表示客户端主动关闭请求。本次测试中，curl 因等待超时主动断开连接，Nginx 随后记录了 499。

### 4. 恢复 PHP 服务

    docker compose start php

再次检查：

    docker compose ps
    curl -I http://127.0.0.1:8080/

恢复后 Web 页面可以正常访问。

## 十、项目实践内容

通过本项目完成了以下实践：

1. 使用 Dockerfile 构建 PHP-FPM 自定义镜像。
2. 使用 Docker Compose 编排 Nginx、PHP-FPM 和 MySQL。
3. 配置容器之间的内部网络通信。
4. 配置 MySQL 健康检查和服务依赖。
5. 使用 Docker 命名卷实现数据库数据持久化。
6. 编写 Shell 脚本管理容器服务。
7. 编写数据库备份脚本。
8. 通过停止 PHP 容器模拟服务故障，并结合日志进行排查。
9. 使用 Git 管理项目代码。

## 十一、项目说明

本项目属于个人学习实践项目，主要用于验证 Docker Compose 多容器部署及基础运维操作。

目前实现的是单机容器部署，不包含负载均衡、高可用、自动故障迁移等生产级能力。
