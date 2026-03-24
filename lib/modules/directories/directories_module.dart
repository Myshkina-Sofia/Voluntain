import 'package:flutter/material.dart';

import '../../core/permissions/capability.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/module_page.dart';

class DirectoriesModule extends StatelessWidget {
  const DirectoriesModule({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ModulePage(
      title: 'Справочники',
      role: state.currentUser!.role,
      canItems: const <CapabilityItem>[
        CapabilityItem(
          capability: Capability.manageDirectories,
          note: 'Навыки, категории событий, статусы и шаблоны.',
        ),
      ],
      footer: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Справочники платформы:'),
              SizedBox(height: 8),
              Text('• Категории мероприятий'),
              Text('• Навыки волонтёров'),
              Text('• Статусы заявок и событий'),
            ],
          ),
        ),
      ),
    );
  }
}
