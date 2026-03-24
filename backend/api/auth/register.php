<?php

declare(strict_types=1);

require __DIR__ . '/../_bootstrap.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    respond(405, ['message' => 'Method not allowed.']);
}

$payload = request_json();
$name = trim((string) ($payload['name'] ?? ''));
$email = trim((string) ($payload['email'] ?? ''));
$phone = trim((string) ($payload['phone'] ?? ''));
$password = (string) ($payload['password'] ?? '');
$role = normalize_role((string) ($payload['role'] ?? ''));

if ($name === '' || $email === '' || $phone === '' || $password === '') {
    respond(422, ['message' => 'Заполните все поля регистрации.']);
}

$pdo = db($config);

try {
    $stmt = $pdo->prepare(
        'INSERT INTO users (
            id,
            role,
            email,
            phone,
            password_hash,
            full_name,
            skills,
            rating,
            confirmed_hours,
            is_blocked
        ) VALUES (
            UUID_TO_BIN(UUID(), 1),
            :role,
            :email,
            :phone,
            :password_hash,
            :full_name,
            :skills,
            0,
            0,
            0
        )'
    );

    $stmt->execute([
        'role' => $role,
        'email' => $email,
        'phone' => $phone,
        'password_hash' => password_hash($password, PASSWORD_DEFAULT),
        'full_name' => $name,
        'skills' => json_encode([], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES),
    ]);
} catch (PDOException $exception) {
    if ((int) $exception->getCode() === 23000) {
        respond(409, ['message' => 'Пользователь с таким e-mail или телефоном уже существует.']);
    }

    respond(500, ['message' => 'Не удалось создать пользователя.']);
}

$user = fetch_user_by_email($pdo, $email);
if ($user === null) {
    respond(500, ['message' => 'Пользователь создан, но не найден для ответа.']);
}

respond(201, [
    'user' => map_user($user),
]);
