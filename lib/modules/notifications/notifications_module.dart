import 'package:flutter/material.dart';

import '../../core/permissions/capability.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/module_page.dart';

class NotificationsModule extends StatelessWidget {
  const NotificationsModule({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ModulePage(
      title: 'Уведомления',
      role: state.currentUser!.role,
      canItems: const <CapabilityItem>[
        CapabilityItem(
          capability: Capability.eventChat,
          note: 'Системные уведомления о заявках, статусах и часах.',
        ),
      ],
      footer: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Примеры уведомлений:'),
              SizedBox(height: 8),
              Text('• Заявка на событие "Субботник в парке" принята.'),
              Text('• Вам начислено 4 подтверждённых часа.'),
              Text('• Организация ожидает верификацию администратором.'),
            ],
          ),
        ),
      ),
    );
  }
}
