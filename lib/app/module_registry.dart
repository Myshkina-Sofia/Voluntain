import 'package:flutter/material.dart';

import '../core/modules/module_definition.dart';
import '../core/permissions/capability.dart';
import '../core/state/app_state.dart';
import '../modules/admin/admin_module.dart';
import '../modules/analytics/analytics_module.dart';
import '../modules/applications/applications_module.dart';
import '../modules/audit/audit_module.dart';
import '../modules/auth/auth_module.dart';
import '../modules/chat/chat_module.dart';
import '../modules/directories/directories_module.dart';
import '../modules/events/events_module.dart';
import '../modules/notifications/notifications_module.dart';
import '../modules/organizations/organizations_module.dart';
import '../modules/profile/profile_module.dart';
import '../modules/reviews/reviews_module.dart';

List<ModuleDefinition> moduleRegistry(AppState state) {
  return <ModuleDefinition>[
    ModuleDefinition(
      id: 'auth',
      title: 'Пользователи',
      description: 'Регистрация, профиль, навыки, история, отзывы',
      icon: Icons.person_add_alt_1,
      requiredAnyCapabilities: {Capability.register},
      builder: (_) => AuthModule(state: state),
    ),
    ModuleDefinition(
      id: 'profile',
      title: 'Профиль',
      description: 'Редактирование профиля, навыки, часы и рейтинг',
      icon: Icons.badge,
      requiredAnyCapabilities: {Capability.editProfile},
      builder: (_) => ProfileModule(state: state),
    ),
    ModuleDefinition(
      id: 'organizations',
      title: 'Организации',
      description: 'Создание, верификация и участники организации',
      icon: Icons.apartment,
      requiredAnyCapabilities: {
        Capability.createOrganization,
        Capability.verifyOrganizations,
        Capability.manageOrganizationMembers,
      },
      builder: (_) => OrganizationsModule(state: state),
    ),
    ModuleDefinition(
      id: 'events',
      title: 'Мероприятия',
      description: 'Поиск, создание, геолокация, требования и лимиты',
      icon: Icons.event,
      requiredAnyCapabilities: {
        Capability.searchEvents,
        Capability.createProjectsAndEvents,
      },
      builder: (_) => EventsModule(state: state),
    ),
    ModuleDefinition(
      id: 'applications',
      title: 'Заявки',
      description: 'Подача, принятие/отклонение, отметка присутствия',
      icon: Icons.assignment_turned_in,
      requiredAnyCapabilities: {
        Capability.submitApplications,
        Capability.reviewApplications,
      },
      builder: (_) => ApplicationsModule(state: state),
    ),
    ModuleDefinition(
      id: 'chat',
      title: 'Коммуникация',
      description: 'Чат мероприятия и общение с волонтёрами',
      icon: Icons.chat,
      requiredAnyCapabilities: {
        Capability.eventChat,
        Capability.communicateWithVolunteers,
      },
      builder: (_) => ChatModule(state: state),
    ),
    ModuleDefinition(
      id: 'notifications',
      title: 'Уведомления',
      description: 'Системные уведомления по событиям и заявкам',
      icon: Icons.notifications,
      requiredAnyCapabilities: {Capability.eventChat},
      builder: (_) => NotificationsModule(state: state),
    ),
    ModuleDefinition(
      id: 'reviews',
      title: 'Репутация',
      description: 'Отзывы, рейтинг волонтёра, подтверждённые часы',
      icon: Icons.star,
      requiredAnyCapabilities: {
        Capability.leaveReviews,
        Capability.confirmParticipationAndHours,
        Capability.moderateEventsAndReviews,
      },
      builder: (_) => ReviewsModule(state: state),
    ),
    ModuleDefinition(
      id: 'analytics',
      title: 'Аналитика',
      description: 'Метрики и эффективность мероприятий организатора',
      icon: Icons.query_stats,
      requiredAnyCapabilities: {Capability.viewOwnAnalytics},
      builder: (_) => AnalyticsModule(state: state),
    ),
    ModuleDefinition(
      id: 'admin',
      title: 'Администрирование',
      description: 'Блокировки пользователей и модерация платформы',
      icon: Icons.gpp_good,
      requiredAnyCapabilities: {
        Capability.blockUsersGlobally,
        Capability.moderateEventsAndReviews,
      },
      builder: (_) => AdminModule(state: state),
    ),
    ModuleDefinition(
      id: 'directories',
      title: 'Справочники',
      description: 'Управление системными справочниками',
      icon: Icons.menu_book,
      requiredAnyCapabilities: {Capability.manageDirectories},
      builder: (_) => DirectoriesModule(state: state),
    ),
    ModuleDefinition(
      id: 'audit',
      title: 'Аудит',
      description: 'Просмотр действий и проверок',
      icon: Icons.history,
      requiredAnyCapabilities: {Capability.viewAudit},
      builder: (_) => AuditModule(state: state),
    ),
  ];
}
