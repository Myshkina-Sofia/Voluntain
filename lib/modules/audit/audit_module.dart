import 'package:flutter/material.dart';

import '../../core/permissions/capability.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/module_page.dart';

class AuditModule extends StatelessWidget {
  const AuditModule({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ModulePage(
      title: 'Аудит',
      role: state.currentUser!.role,
      canItems: const <CapabilityItem>[
        CapabilityItem(
          capability: Capability.viewAudit,
          note: 'Просмотр журналов действий пользователей и модерации.',
        ),
      ],
      footer: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Последние записи аудита:'),
              SizedBox(height: 8),
              Text(
                '• admin@voluntain.app верифицировал организацию "ЭкоГород".',
              ),
              Text('• organizer@voluntain.app принял 4 заявки на событие e1.'),
              Text('• volunteer@voluntain.app оставил отзыв r3.'),
            ],
          ),
        ),
      ),
    );
  }
}
