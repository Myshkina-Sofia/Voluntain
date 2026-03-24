<?php

declare(strict_types=1);

require __DIR__ . '/../_bootstrap.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    respond(405, ['message' => 'Method not allowed.']);
}

$payload = request_json();
$email = trim((string) ($payload['email'] ?? ''));
$password = (string) ($payload['password'] ?? '');

if ($email === '' || $password === '') {
    respond(422, ['message' => 'Заполните e-mail и пароль.']);
}

$pdo = db($config);
$user = fetch_user_by_email($pdo, $email);

if ($user === null || !password_verify($password, (string) $user['password_hash'])) {
    respond(401, ['message' => 'Неверный e-mail или пароль.']);
}

respond(200, [
    'user' => map_user($user),
]);
