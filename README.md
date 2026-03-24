# Voluntain

## Auth API

Кнопки `Войти` и `Регистрация` теперь отправляют HTTP-запросы в backend API. Flutter-приложение не подключается к MySQL напрямую.

### Что добавлено

- Клиент в приложении: `lib/core/services/auth_api_service.dart`
- Серверные PHP-эндпоинты:
  - `backend/api/auth/login.php`
  - `backend/api/auth/register.php`
- Пример серверного конфига: `backend/api/config.example.php`

### Как подключить к вашей БД

1. Скопируйте `backend/api/config.example.php` в `backend/api/config.php`
2. Заполните в `config.php` пользователя и пароль от MySQL
3. Залейте папку `backend/api` на ваш PHP-хостинг
4. Убедитесь, что публично доступны:
   - `/api/auth/login.php`
   - `/api/auth/register.php`
5. Запускайте Flutter с публичным URL этого API:

```powershell
flutter run --dart-define=API_BASE_URL=https://your-domain.ru/api
```

### Важно

- `server58.hosting.reg.ru:1500` должен использоваться только сервером
- логин/пароль от MySQL нельзя хранить внутри Flutter-приложения
- регистрация сейчас создаёт только роли `volunteer` и `organizer`
