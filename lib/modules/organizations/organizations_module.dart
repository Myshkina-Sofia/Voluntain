import 'package:flutter/material.dart';

import '../../core/permissions/capability.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/module_page.dart';

class OrganizationsModule extends StatelessWidget {
  const OrganizationsModule({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final role = state.currentUser!.role;
    return ModulePage(
      title: 'Организации',
      role: role,
      canItems: const <CapabilityItem>[
        CapabilityItem(
          capability: Capability.createOrganization,
          note: 'Создание организации организатором.',
        ),
        CapabilityItem(
          capability: Capability.manageOrganizationMembers,
          note: 'Управление участниками в своей организации.',
        ),
        CapabilityItem(
          capability: Capability.verifyOrganizations,
          note: 'Верификация организаций администратором.',
        ),
      ],
      cannotItems: const <String>[
        'Организатор не модерирует чужие организации.',
        'Волонтёр не управляет организациями.',
      ],
    );
  }
}
