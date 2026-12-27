FROM php:8.3-fpm

# 安装 MySQL PDO 扩展
RUN docker-php-ext-install pdo_mysql

# 设置工作目录
WORKDIR /var/www/html

# PHP-FPM 监听容器内部 9000 端口
EXPOSE 9000
