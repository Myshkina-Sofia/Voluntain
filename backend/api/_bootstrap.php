<?php

declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Headers: Content-Type');
header('Access-Control-Allow-Methods: POST, OPTIONS');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

$configFile = __DIR__ . '/config.php';
if (!file_exists($configFile)) {
    respond(500, ['message' => 'Server config.php was not found.']);
}

$config = require $configFile;

function respond(int $status, array $payload): never
{
    http_response_code($status);
    echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

function request_json(): array
{
    $raw = file_get_contents('php://input');
    $decoded = json_decode($raw ?: '{}', true);

    if (!is_array($decoded)) {
        respond(400, ['message' => 'Invalid JSON body.']);
    }

    return $decoded;
}

function db(array $config): PDO
{
    $db = $config['db'] ?? null;
    if (!is_array($db)) {
        respond(500, ['message' => 'Database config is invalid.']);
    }

    $dsn = sprintf(
        'mysql:host=%s;port=%d;dbname=%s;charset=%s',
        $db['host'],
        $db['port'],
        $db['database'],
        $db['charset'] ?? 'utf8mb4'
    );

    try {
        return new PDO(
            $dsn,
            $db['username'],
            $db['password'],
            [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            ]
        );
    } catch (PDOException $exception) {
        respond(500, ['message' => 'Database connection failed.']);
    }
}

function normalize_role(string $role): string
{
    $allowed = ['volunteer', 'organizer'];
    if (!in_array($role, $allowed, true)) {
        respond(422, ['message' => 'Недопустимая роль.']);
    }

    return $role;
}

function map_user(array $row): array
{
    $skills = json_decode($row['skills'] ?? '[]', true);
    if (!is_array($skills)) {
        $skills = [];
    }

    return [
        'id' => (string) ($row['id'] ?? ''),
        'name' => (string) ($row['name'] ?? ''),
        'email' => (string) ($row['email'] ?? ''),
        'role' => (string) ($row['role'] ?? 'volunteer'),
        'skills' => array_values(array_map('strval', $skills)),
        'confirmedHours' => (int) ($row['confirmed_hours'] ?? 0),
        'rating' => (float) ($row['rating'] ?? 0),
    ];
}

function fetch_user_by_email(PDO $pdo, string $email): ?array
{
    $stmt = $pdo->prepare(
        'SELECT BIN_TO_UUID(id, 1) AS id, role, email, full_name AS name, skills, confirmed_hours, rating, password_hash
         FROM users
         WHERE email = :email
         LIMIT 1'
    );
    $stmt->execute(['email' => $email]);
    $row = $stmt->fetch();

    return $row === false ? null : $row;
}
