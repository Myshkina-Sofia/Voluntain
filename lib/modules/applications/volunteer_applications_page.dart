import 'package:flutter/material.dart';

import '../../core/models/domain_models.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/app_drawers.dart';
import '../../core/widgets/notifications_button.dart';
import '../chat/chat_module.dart';
import '../events/events_module.dart';
import '../participations/volunteer_participations_page.dart';
import '../profile/profile_module.dart';

class VolunteerApplicationsPage extends StatelessWidget {
  const VolunteerApplicationsPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Мои заявки'),
              automaticallyImplyLeading: false,
              leading: const DrawerMenuButton(),
              actions: [NotificationsButton(state: state)],
              bottom: const TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: 'На рассмотрении'),
                  Tab(text: 'Приняты'),
                  Tab(text: 'Отклонены'),
                  Tab(text: 'Завершённые'),
                ],
              ),
            ),
            drawer: VolunteerMenuDrawer(
              state: state,
              onHome: () => goMenuHome(context),
              onApplications: () => openMenuPage(
                context,
                VolunteerApplicationsPage(state: state),
              ),
              onParticipations: () => openMenuPage(
                context,
                VolunteerParticipationsPage(state: state),
              ),
              onChats: () => openMenuPage(context, ChatModule(state: state)),
              onProfile: () =>
                  openMenuPage(context, ProfileModule(state: state)),
              onLogout: state.logout,
            ),
            body: TabBarView(
              children: [
                _ApplicationsTab(state: state, filter: _ApplicationTab.pending),
                _ApplicationsTab(
                  state: state,
                  filter: _ApplicationTab.approved,
                ),
                _ApplicationsTab(
                  state: state,
                  filter: _ApplicationTab.rejected,
                ),
                _ApplicationsTab(
                  state: state,
                  filter: _ApplicationTab.completed,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

enum _ApplicationTab { pending, approved, rejected, completed }

class _ApplicationsTab extends StatelessWidget {
  const _ApplicationsTab({required this.state, required this.filter});

  final AppState state;
  final _ApplicationTab filter;

  @override
  Widget build(BuildContext context) {
    final String currentUserId = state.currentUser?.id ?? '';
    final DateTime now = DateTime.now();

    final List<ApplicationItem> items = state.applications.where((application) {
      if (application.volunteerId != currentUserId) return false;

      final EventItem? event = state.eventById(application.eventId);
      if (event == null) return false;

      final bool isCompleted =
          event.status == EventStatus.finished || event.endAt.isBefore(now);

      return switch (filter) {
        _ApplicationTab.pending =>
          application.status == ApplicationStatus.pending && !isCompleted,
        _ApplicationTab.approved =>
          application.status == ApplicationStatus.approved && !isCompleted,
        _ApplicationTab.rejected =>
          application.status == ApplicationStatus.rejected && !isCompleted,
        _ApplicationTab.completed =>
          application.status == ApplicationStatus.approved && isCompleted,
      };
    }).toList();

    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text('Заявок в этом разделе пока нет.'),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final ApplicationItem application = items[index];
        final EventItem? event = state.eventById(application.eventId);
        if (event == null) return const SizedBox.shrink();

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(child: Text(event.imageEmoji)),
            title: Text(event.title),
            subtitle: Text(
              '${event.organizationName}\n'
              '${_formatDate(event.startAt)} • ${_statusLabel(application, event)}',
            ),
            isThreeLine: true,
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => EventDetailsPage(state: state, event: event),
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _statusLabel(ApplicationItem application, EventItem event) {
    final bool isCompleted =
        event.status == EventStatus.finished ||
        event.endAt.isBefore(DateTime.now());
    if (application.status == ApplicationStatus.approved && isCompleted) {
      return 'Завершено';
    }
    return switch (application.status) {
      ApplicationStatus.pending => 'На рассмотрении',
      ApplicationStatus.approved => 'Принята',
      ApplicationStatus.rejected => 'Отклонена',
    };
  }

  String _formatDate(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String hour = date.hour.toString().padLeft(2, '0');
    final String minute = date.minute.toString().padLeft(2, '0');
    return '$day.$month.${date.year} $hour:$minute';
  }
}

// ignore: unused_element
class _ApplicationEventPage extends StatelessWidget {
  const _ApplicationEventPage({required this.state, required this.event});

  final AppState state;
  final EventItem event;

  @override
  Widget build(BuildContext context) {
    final ApplicationItem? application = state.applicationForCurrentUser(
      event.id,
    );
    final int signedUp = state.applicationsCountForEvent(event.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(event.title),
        actions: [NotificationsButton(state: state)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(event.organizationName),
                  const SizedBox(height: 10),
                  Text(event.fullDescription),
                  const SizedBox(height: 10),
                  Text('Дата: ${_date(event.startAt)} - ${_date(event.endAt)}'),
                  Text('Адрес: ${event.address}'),
                  Text('Формат участия: ${event.participationFormat}'),
                  Text('Требования: ${event.requirements}'),
                  Text('Навыки: ${event.skillsNeeded.join(', ')}'),
                  Text(
                    'Мест: ${event.participantLimit}, записалось: $signedUp',
                  ),
                  const SizedBox(height: 10),
                  if (application != null)
                    Text(
                      'Статус вашей заявки: ${_applicationStatus(application.status)}',
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _date(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String hour = date.hour.toString().padLeft(2, '0');
    final String minute = date.minute.toString().padLeft(2, '0');
    return '$day.$month.${date.year} $hour:$minute';
  }

  String _applicationStatus(ApplicationStatus status) {
    return switch (status) {
      ApplicationStatus.pending => 'На рассмотрении',
      ApplicationStatus.approved => 'Принята',
      ApplicationStatus.rejected => 'Отклонена',
    };
  }
}
