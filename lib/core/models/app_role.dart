enum AppRole { volunteer, organizer, admin }

extension AppRoleMeta on AppRole {
  String get title {
    return switch (this) {
      AppRole.volunteer => 'Волонтёр',
      AppRole.organizer => 'Организатор',
      AppRole.admin => 'Администратор',
    };
  }

  String get description {
    return switch (this) {
      AppRole.volunteer =>
        'Участвует в мероприятиях, получает часы и оставляет отзывы.',
      AppRole.organizer =>
        'Создаёт организацию и мероприятия, обрабатывает заявки и подтверждает часы.',
      AppRole.admin =>
        'Модерирует платформу, верифицирует организации и ведёт аудит.',
    };
  }
}

AppRole parseAppRole(String raw) {
  return switch (raw) {
    'volunteer' => AppRole.volunteer,
    'organizer' => AppRole.organizer,
    'admin' => AppRole.admin,
    _ => throw FormatException('Unknown role: $raw'),
  };
}
