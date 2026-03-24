import 'package:flutter/material.dart';

import '../../core/state/app_state.dart';
import '../../core/widgets/app_drawers.dart';
import '../../core/widgets/notifications_button.dart';
import '../applications/applications_module.dart';
import '../chat/chat_module.dart';
import '../events/events_module.dart';
import '../profile/profile_module.dart';

class OrganizerSettingsPage extends StatelessWidget {
  const OrganizerSettingsPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
        automaticallyImplyLeading: false,
        leading: const DrawerMenuButton(),
        actions: [NotificationsButton(state: state)],
      ),
      drawer: OrganizerMenuDrawer(
        state: state,
        onHome: () => goMenuHome(context),
        onEvents: () => openMenuPage(context, EventsModule(state: state)),
        onApplications: () =>
            openMenuPage(context, ApplicationsModule(state: state)),
        onChats: () => openMenuPage(context, ChatModule(state: state)),
        onProfile: () => openMenuPage(context, ProfileModule(state: state)),
        onSettings: () => Navigator.of(context).pop(),
        onLogout: state.logout,
      ),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text('Настройки организатора будут здесь.'),
          ),
        ),
      ),
    );
  }
}
