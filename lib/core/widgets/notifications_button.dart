import 'package:flutter/material.dart';

import '../models/domain_models.dart';
import '../state/app_state.dart';

class NotificationsButton extends StatelessWidget {
  const NotificationsButton({
    super.key,
    required this.state,
  });

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final List<AppNotificationItem> notifications = state
            .notificationsForCurrentUser();
        final int count = notifications.length;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              tooltip: 'Уведомления',
              onPressed: () => _openNotificationsPanel(context, notifications),
              icon: const Icon(Icons.notifications_none),
            ),
            if (count > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF9BEED3),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0xFF0A224D)),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF03213E),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _openNotificationsPanel(
    BuildContext context,
    List<AppNotificationItem> notifications,
  ) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'notifications',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (context, animation, secondaryAnimation) {
        final double maxHeight = MediaQuery.sizeOf(context).height * 0.62;
        return SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: Material(
              color: Colors.transparent,
              child: Container(
                constraints: BoxConstraints(maxHeight: maxHeight),
                margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                decoration: BoxDecoration(
                  color: const Color(0xFF112D59),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0x6696DDF0)),
                ),
                child: Column(
                  children: [
                    Container(
                      height: 3,
                      width: 42,
                      margin: const EdgeInsets.only(top: 10, bottom: 8),
                      decoration: BoxDecoration(
                        color: const Color(0x669BEED3),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(12, 0, 12, 8),
                      child: Row(
                        children: [
                          Text(
                            'Уведомления',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _NotificationsList(
                        notifications: notifications,
                        iconForType: _iconForType,
                        formatDateTime: _formatDateTime,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, _, child) {
        final CurvedAnimation curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -0.2),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    );
  }

  IconData _iconForType(AppNotificationType type) {
    return switch (type) {
      AppNotificationType.newApplication => Icons.assignment_ind_outlined,
      AppNotificationType.applicationStatusChanged =>
        Icons.assignment_turned_in_outlined,
      AppNotificationType.newMessage => Icons.chat_bubble_outline,
    };
  }

  String _formatDateTime(DateTime dateTime) {
    final DateTime local = dateTime.toLocal();
    final String day = local.day.toString().padLeft(2, '0');
    final String month = local.month.toString().padLeft(2, '0');
    final String hour = local.hour.toString().padLeft(2, '0');
    final String minute = local.minute.toString().padLeft(2, '0');
    return '$day.$month.${local.year} $hour:$minute';
  }
}

class _NotificationsList extends StatelessWidget {
  const _NotificationsList({
    required this.notifications,
    required this.iconForType,
    required this.formatDateTime,
  });

  final List<AppNotificationItem> notifications;
  final IconData Function(AppNotificationType type) iconForType;
  final String Function(DateTime dateTime) formatDateTime;

  @override
  Widget build(BuildContext context) {
    if (notifications.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Пока нет уведомлений'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      itemCount: notifications.length,
      separatorBuilder: (_, index) => const Divider(height: 14),
      itemBuilder: (context, index) {
        final AppNotificationItem item = notifications[index];
        return ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: Icon(iconForType(item.type), size: 22),
          title: Text(
            item.title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text('${item.body}\n${formatDateTime(item.createdAt)}'),
          isThreeLine: true,
        );
      },
    );
  }
}
