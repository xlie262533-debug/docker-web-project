<?php
$host = getenv('DB_HOST') ?: 'mysql';
$db   = getenv('DB_NAME') ?: 'webapp';
$user = getenv('DB_USER') ?: 'webuser';
$pass = getenv('DB_PASSWORD') ?: '';

try {
    $dsn = "mysql:host={$host};dbname={$db};charset=utf8mb4";
    $pdo = new PDO($dsn, $user, $pass, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    exit('数据库连接失败，请检查服务配置。');
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $content = trim($_POST['content'] ?? '');

    if ($content !== '') {
        $stmt = $pdo->prepare('INSERT INTO messages (content) VALUES (:content)');
        $stmt->execute(['content' => $content]);
    }

    header('Location: /');
    exit;
}

$messages = $pdo->query(
    'SELECT id, content, created_at FROM messages ORDER BY id DESC'
)->fetchAll();
?>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Docker Compose Web Demo</title>
</head>
<body>
    <h1>Docker Compose 多容器部署演示</h1>

    <form method="post">
        <input type="text" name="content" maxlength="255"
               placeholder="输入一条消息" required>
        <button type="submit">提交</button>
    </form>

    <h2>数据库消息记录</h2>
    <?php foreach ($messages as $message): ?>
        <p>
            #<?= (int)$message['id'] ?>
            <?= htmlspecialchars($message['content'], ENT_QUOTES, 'UTF-8') ?>
            <small><?= htmlspecialchars($message['created_at'], ENT_QUOTES, 'UTF-8') ?></small>
        </p>
    <?php endforeach; ?>
</body>
</html>
