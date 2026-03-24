enum Capability {
  register,
  editProfile,
  searchEvents,
  submitApplications,
  eventChat,
  participateAndGetHours,
  leaveReviews,
  createOrganization,
  createProjectsAndEvents,
  reviewApplications,
  communicateWithVolunteers,
  confirmParticipationAndHours,
  viewOwnAnalytics,
  blockUsersGlobally,
  moderateEventsAndReviews,
  verifyOrganizations,
  manageDirectories,
  viewAudit,
  manageOrganizationMembers,
}

extension CapabilityTitle on Capability {
  String get title {
    return switch (this) {
      Capability.register => 'Регистрация и редактирование профиля',
      Capability.editProfile => 'Профиль, навыки, история участия',
      Capability.searchEvents => 'Поиск мероприятий',
      Capability.submitApplications => 'Подача заявки и отклик',
      Capability.eventChat => 'Чат мероприятия и уведомления',
      Capability.participateAndGetHours => 'Участие и получение часов',
      Capability.leaveReviews => 'Отзывы и рейтинг',
      Capability.createOrganization => 'Создание организации',
      Capability.createProjectsAndEvents => 'Создание проектов и мероприятий',
      Capability.reviewApplications => 'Принятие/отклонение заявок',
      Capability.communicateWithVolunteers => 'Коммуникация с волонтёрами',
      Capability.confirmParticipationAndHours =>
        'Подтверждение участия и часов',
      Capability.viewOwnAnalytics => 'Аналитика по своим событиям',
      Capability.blockUsersGlobally => 'Глобальная блокировка пользователей',
      Capability.moderateEventsAndReviews => 'Модерация мероприятий и отзывов',
      Capability.verifyOrganizations => 'Верификация организаций',
      Capability.manageDirectories => 'Управление справочниками',
      Capability.viewAudit => 'Просмотр аудита',
      Capability.manageOrganizationMembers =>
        'Управление участниками организации',
    };
  }
}
