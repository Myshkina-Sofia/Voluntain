import 'package:flutter/material.dart';

import '../../core/models/domain_models.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/app_drawers.dart';
import '../../core/widgets/notifications_button.dart';
import '../applications/volunteer_applications_page.dart';
import '../chat/chat_module.dart';
import '../profile/profile_module.dart';

class VolunteerParticipationsPage extends StatelessWidget {
  const VolunteerParticipationsPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final DateTime now = DateTime.now();
        final List<ParticipationItem> items = state
            .participationsForCurrentUser()
            .where((item) {
              final EventItem? event = state.eventById(item.eventId);
              if (event == null) return false;
              return event.status == EventStatus.finished ||
                  event.endAt.isBefore(now);
            })
            .toList();

        final int totalHours = items.fold<int>(
          0,
          (sum, item) => sum + item.confirmedHours,
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Мои участия'),
            automaticallyImplyLeading: false,
            leading: const DrawerMenuButton(),
            actions: [NotificationsButton(state: state)],
          ),
          drawer: VolunteerMenuDrawer(
            state: state,
            onHome: () => goMenuHome(context),
            onApplications: () =>
                openMenuPage(context, VolunteerApplicationsPage(state: state)),
            onParticipations: () => openMenuPage(
              context,
              VolunteerParticipationsPage(state: state),
            ),
            onChats: () => openMenuPage(context, ChatModule(state: state)),
            onProfile: () => openMenuPage(context, ProfileModule(state: state)),
            onLogout: state.logout,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.hourglass_bottom_outlined),
                  title: const Text('Общий счётчик часов волонтёрства'),
                  subtitle: Text('$totalHours ч'),
                ),
              ),
              if (items.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Завершённых мероприятий пока нет.'),
                  ),
                ),
              for (final ParticipationItem participation in items)
                _ParticipationCard(state: state, participation: participation),
            ],
          ),
        );
      },
    );
  }
}

class _ParticipationCard extends StatelessWidget {
  const _ParticipationCard({required this.state, required this.participation});

  final AppState state;
  final ParticipationItem participation;

  @override
  Widget build(BuildContext context) {
    final EventItem? event = state.eventById(participation.eventId);
    if (event == null) return const SizedBox.shrink();

    final bool hasReview = state.hasReviewFromCurrentUser(event.id);

    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(child: Text(event.imageEmoji)),
              title: Text(event.title),
              subtitle: Text(
                '${event.organizationName}\n${_formatDate(event.startAt)}',
              ),
              isThreeLine: true,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        _ParticipationEventPage(state: state, event: event),
                  ),
                );
              },
            ),
            const SizedBox(height: 4),
            Text('Статус посещения: ${_attendanceLabel(participation.status)}'),
            Text('Подтверждённые часы: ${participation.confirmedHours}'),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _onReviewPressed(context, event.id, hasReview),
              icon: Icon(
                hasReview
                    ? Icons.rate_review_outlined
                    : Icons.add_comment_outlined,
              ),
              label: Text(hasReview ? 'Смотреть отзыв' : 'Добавить отзыв'),
            ),
          ],
        ),
      ),
    );
  }

  void _onReviewPressed(BuildContext context, String eventId, bool hasReview) {
    if (hasReview) {
      final ReviewItem? review = state.reviewFromCurrentUser(eventId);
      if (review == null) return;
      showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Ваш отзыв'),
          content: Text('Оценка: ${review.rating}/5\n\n${review.message}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Закрыть'),
            ),
          ],
        ),
      );
      return;
    }

    int rating = 5;
    final TextEditingController messageController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text('Добавить отзыв'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: rating,
                decoration: const InputDecoration(labelText: 'Оценка'),
                items: const <int>[1, 2, 3, 4, 5]
                    .map(
                      (value) => DropdownMenuItem<int>(
                        value: value,
                        child: Text('$value'),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setStateDialog(() => rating = value ?? 5),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: messageController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Текст отзыва',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () {
                final String message = messageController.text.trim();
                if (message.isEmpty) return;
                state.addReviewFromCurrentUser(
                  eventId: eventId,
                  rating: rating,
                  message: message,
                );
                Navigator.of(context).pop();
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    ).whenComplete(messageController.dispose);
  }
}

class _ParticipationEventPage extends StatelessWidget {
  const _ParticipationEventPage({required this.state, required this.event});

  final AppState state;
  final EventItem event;

  @override
  Widget build(BuildContext context) {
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
                  Text(
                    'Дата: ${_formatDate(event.startAt)} - ${_formatDate(event.endAt)}',
                  ),
                  Text('Адрес: ${event.address}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _attendanceLabel(AttendanceStatus status) {
  return switch (status) {
    AttendanceStatus.pending => 'На подтверждении',
    AttendanceStatus.attended => 'Посещение подтверждено',
    AttendanceStatus.absent => 'Не присутствовал',
  };
}

String _formatDate(DateTime dateTime) {
  final String day = dateTime.day.toString().padLeft(2, '0');
  final String month = dateTime.month.toString().padLeft(2, '0');
  final String hour = dateTime.hour.toString().padLeft(2, '0');
  final String minute = dateTime.minute.toString().padLeft(2, '0');
  return '$day.$month.${dateTime.year} $hour:$minute';
}
