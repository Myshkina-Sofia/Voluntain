import 'package:flutter/material.dart';

import '../../core/permissions/capability.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/module_page.dart';

class AdminModule extends StatelessWidget {
  const AdminModule({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ModulePage(
      title: 'Администрирование',
      role: state.currentUser!.role,
      canItems: const <CapabilityItem>[
        CapabilityItem(
          capability: Capability.blockUsersGlobally,
          note: 'Глобальная блокировка пользователей.',
        ),
        CapabilityItem(
          capability: Capability.moderateEventsAndReviews,
          note: 'Модерация мероприятий и отзывов.',
        ),
        CapabilityItem(
          capability: Capability.verifyOrganizations,
          note: 'Проверка и верификация организаций.',
        ),
      ],
      cannotItems: const <String>[
        'Организатор не может блокировать пользователей глобально.',
      ],
    );
  }
}
