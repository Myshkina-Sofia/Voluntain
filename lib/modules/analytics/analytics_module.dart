import 'package:flutter/material.dart';

import '../../core/permissions/capability.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/module_page.dart';

class AnalyticsModule extends StatelessWidget {
  const AnalyticsModule({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ModulePage(
      title: 'Аналитика',
      role: state.currentUser!.role,
      canItems: const <CapabilityItem>[
        CapabilityItem(
          capability: Capability.viewOwnAnalytics,
          note: 'Просмотр метрик по своим событиям.',
        ),
      ],
      cannotItems: const <String>[
        'Организатор не видит глобальные админ-метрики.',
      ],
      footer: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('KPI по событиям:'),
              SizedBox(height: 8),
              Text('• Активных мероприятий: 2'),
              Text('• Средний отклик: 14 волонтёров'),
              Text('• Подтверждённых часов за месяц: 96'),
            ],
          ),
        ),
      ),
    );
  }
}
