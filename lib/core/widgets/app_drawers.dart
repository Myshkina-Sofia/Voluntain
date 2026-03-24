import 'package:flutter/material.dart';

import '../state/app_state.dart';

void goMenuHome(BuildContext context) {
  final NavigatorState navigator = Navigator.of(context);
  navigator.pop();
  navigator.popUntil((route) => route.isFirst);
}

void openMenuPage(BuildContext context, Widget page) {
  final NavigatorState navigator = Navigator.of(context);
  navigator.pop();
  navigator.popUntil((route) => route.isFirst);
  navigator.push(MaterialPageRoute<void>(builder: (_) => page));
}

class DrawerMenuButton extends StatelessWidget {
  const DrawerMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (buttonContext) {
        return IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => Scaffold.of(buttonContext).openDrawer(),
        );
      },
    );
  }
}

class VolunteerMenuDrawer extends StatelessWidget {
  const VolunteerMenuDrawer({
    super.key,
    required this.state,
    required this.onHome,
    required this.onApplications,
    required this.onParticipations,
    required this.onChats,
    required this.onProfile,
    this.onLogout,
  });

  final AppState state;
  final VoidCallback onHome;
  final VoidCallback onApplications;
  final VoidCallback onParticipations;
  final VoidCallback onChats;
  final VoidCallback onProfile;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final user = state.currentUser;
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(user?.name ?? 'Волонтёр'),
              accountEmail: Text(user?.email ?? ''),
              currentAccountPicture: const CircleAvatar(
                child: Icon(Icons.volunteer_activism),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Главная'),
              onTap: onHome,
            ),
            ListTile(
              leading: const Icon(Icons.assignment_outlined),
              title: const Text('Мои заявки'),
              onTap: onApplications,
            ),
            ListTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: const Text('Мои участия'),
              onTap: onParticipations,
            ),
            ListTile(
              leading: const Icon(Icons.chat_bubble_outline),
              title: const Text('Чаты'),
              onTap: onChats,
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Профиль'),
              onTap: onProfile,
            ),
            if (onLogout != null) const Divider(),
            if (onLogout != null)
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Выйти'),
                onTap: () {
                  Navigator.of(context).pop();
                  onLogout?.call();
                },
              ),
          ],
        ),
      ),
    );
  }
}

class OrganizerMenuDrawer extends StatelessWidget {
  const OrganizerMenuDrawer({
    super.key,
    required this.state,
    required this.onHome,
    required this.onEvents,
    required this.onApplications,
    required this.onChats,
    required this.onProfile,
    required this.onSettings,
    this.onLogout,
  });

  final AppState state;
  final VoidCallback onHome;
  final VoidCallback onEvents;
  final VoidCallback onApplications;
  final VoidCallback onChats;
  final VoidCallback onProfile;
  final VoidCallback onSettings;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final user = state.currentUser;
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(user?.name ?? 'Организатор'),
              accountEmail: Text(user?.email ?? ''),
              currentAccountPicture: const CircleAvatar(
                child: Icon(Icons.business_center_outlined),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Главная'),
              onTap: onHome,
            ),
            ListTile(
              leading: const Icon(Icons.event_outlined),
              title: const Text('Мероприятия'),
              onTap: onEvents,
            ),
            ListTile(
              leading: const Icon(Icons.assignment_outlined),
              title: const Text('Заявки'),
              onTap: onApplications,
            ),
            ListTile(
              leading: const Icon(Icons.chat_bubble_outline),
              title: const Text('Чаты'),
              onTap: onChats,
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Профиль'),
              onTap: onProfile,
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Настройки'),
              onTap: onSettings,
            ),
            if (onLogout != null) const Divider(),
            if (onLogout != null)
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Выйти'),
                onTap: () {
                  Navigator.of(context).pop();
                  onLogout?.call();
                },
              ),
          ],
        ),
      ),
    );
  }
}
