import 'package:flutter/material.dart';

import '../../core/permissions/capability.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/module_page.dart';

class AuthModule extends StatelessWidget {
  const AuthModule({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final role = state.currentUser!.role;
    return ModulePage(
      title: 'Пользователи',
      role: role,
      canItems: const <CapabilityItem>[
        CapabilityItem(
          capability: Capability.register,
          note: 'Регистрация через email или телефон.',
        ),
        CapabilityItem(
          capability: Capability.editProfile,
          note: 'Редактирование профиля, навыков и истории участия.',
        ),
      ],
      cannotItems: const <String>[
        'Волонтёр не может создавать мероприятия.',
        'Организатор не может блокировать пользователей глобально.',
      ],
    );
  }
}
