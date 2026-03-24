import 'package:flutter/material.dart';

import '../../core/models/app_role.dart';
import '../../core/models/domain_models.dart';
import '../../core/permissions/capability.dart';
import '../../core/permissions/permission_matrix.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/app_drawers.dart';
import '../../core/widgets/module_page.dart';
import '../../core/widgets/notifications_button.dart';
import '../chat/chat_module.dart';
import '../events/events_module.dart';
import '../profile/profile_module.dart';
import '../settings/organizer_settings_page.dart';

class ApplicationsModule extends StatelessWidget {
  const ApplicationsModule({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final user = state.currentUser!;
    if (user.role == AppRole.organizer) {
      return OrganizerApplicationsPage(state: state);
    }

    final bool canReview = PermissionMatrix.can(
      user.role,
      Capability.reviewApplications,
    );

    return ModulePage(
      title: 'Заявки',
      role: user.role,
      canItems: const <CapabilityItem>[
        CapabilityItem(
          capability: Capability.submitApplications,
          note: 'Подача заявки волонтёром.',
        ),
        CapabilityItem(
          capability: Capability.reviewApplications,
          note: 'Принятие и отклонение заявок организатором.',
        ),
        CapabilityItem(
          capability: Capability.confirmParticipationAndHours,
          note: 'Подтверждение участия и часов.',
        ),
      ],
      footer: Column(
        children: [
          for (final application in state.applications)
            Card(
              child: ListTile(
                title: Text(
                  '${application.volunteerName} • ${application.eventId}',
                ),
                subtitle: Text('Статус: ${_statusLabel(application.status)}'),
                trailing: canReview
                    ? PopupMenuButton<ApplicationStatus>(
                        onSelected: (status) =>
                            state.setApplicationStatus(application.id, status),
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: ApplicationStatus.approved,
                            child: Text('Принять'),
                          ),
                          PopupMenuItem(
                            value: ApplicationStatus.rejected,
                            child: Text('Отклонить'),
                          ),
                          PopupMenuItem(
                            value: ApplicationStatus.pending,
                            child: Text('Вернуть в ожидание'),
                          ),
                        ],
                      )
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

class OrganizerApplicationsPage extends StatelessWidget {
  const OrganizerApplicationsPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final List<EventItem> myEvents = state.eventsForCurrentOrganizer();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Заявки'),
        automaticallyImplyLeading: false,
        leading: const DrawerMenuButton(),
        actions: [NotificationsButton(state: state)],
      ),
      drawer: OrganizerMenuDrawer(
        state: state,
        onHome: () => goMenuHome(context),
        onEvents: () => openMenuPage(context, EventsModule(state: state)),
        onApplications: () =>
            openMenuPage(context, ApplicationsModule(state: state)),
        onChats: () => openMenuPage(context, ChatModule(state: state)),
        onProfile: () => openMenuPage(context, ProfileModule(state: state)),
        onSettings: () =>
            openMenuPage(context, OrganizerSettingsPage(state: state)),
        onLogout: state.logout,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (myEvents.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('У вас пока нет мероприятий и заявок.'),
              ),
            ),
          for (final event in myEvents) ...[
            _EventApplicationsBlock(state: state, event: event),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _EventApplicationsBlock extends StatelessWidget {
  const _EventApplicationsBlock({required this.state, required this.event});

  final AppState state;
  final EventItem event;

  @override
  Widget build(BuildContext context) {
    final List<ApplicationItem> eventApplications = state.applications
        .where((item) => item.eventId == event.id)
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              event.title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (eventApplications.isEmpty)
              const Text('По этому мероприятию пока нет откликов.'),
            for (final application in eventApplications)
              _ApplicationCard(state: state, application: application),
          ],
        ),
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.state, required this.application});

  final AppState state;
  final ApplicationItem application;

  @override
  Widget build(BuildContext context) {
    final _VolunteerMeta meta = _mockVolunteerMeta(application.volunteerId);

    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(radius: 20, child: Text(meta.avatarText)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    application.volunteerName,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Text(_statusLabel(application.status)),
              ],
            ),
            const SizedBox(height: 10),
            Text('Навыки: ${meta.skills.join(', ')}'),
            const SizedBox(height: 4),
            Text('Комментарий: ${meta.comment}'),
            const SizedBox(height: 4),
            Text('Рейтинг / опыт: ${meta.ratingAndExperience}'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: application.status == ApplicationStatus.approved
                      ? null
                      : () => state.setApplicationStatus(
                          application.id,
                          ApplicationStatus.approved,
                        ),
                  child: const Text('Принять'),
                ),
                FilledButton.tonal(
                  onPressed: application.status == ApplicationStatus.rejected
                      ? null
                      : () => state.setApplicationStatus(
                          application.id,
                          ApplicationStatus.rejected,
                        ),
                  child: const Text('Отклонить'),
                ),
                OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Чат с ${application.volunteerName} будет открыт.',
                        ),
                      ),
                    );
                  },
                  child: const Text('Написать'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _VolunteerMeta {
  const _VolunteerMeta({
    required this.avatarText,
    required this.skills,
    required this.comment,
    required this.ratingAndExperience,
  });

  final String avatarText;
  final List<String> skills;
  final String comment;
  final String ratingAndExperience;
}

_VolunteerMeta _mockVolunteerMeta(String volunteerId) {
  if (volunteerId == 'u-volunteer') {
    return const _VolunteerMeta(
      avatarText: 'АВ',
      skills: <String>['Коммуникация', 'Первая помощь', 'Организация'],
      comment: 'Готова работать в первой половине дня.',
      ratingAndExperience: '4.7 • 42 подтвержденных часа',
    );
  }
  return const _VolunteerMeta(
    avatarText: 'В',
    skills: <String>['Ответственность'],
    comment: 'Готов подключиться к мероприятию.',
    ratingAndExperience: '4.5 • Опыт участия в 5 мероприятиях',
  );
}

String _statusLabel(ApplicationStatus status) {
  return switch (status) {
    ApplicationStatus.pending => 'На рассмотрении',
    ApplicationStatus.approved => 'Принята',
    ApplicationStatus.rejected => 'Отклонена',
  };
}
