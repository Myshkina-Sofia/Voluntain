import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../core/models/app_role.dart';
import '../core/models/app_user.dart';
import '../core/models/domain_models.dart';
import '../core/modules/module_definition.dart';
import '../core/services/auth_api_service.dart';
import '../core/state/app_state.dart';
import '../core/widgets/app_drawers.dart';
import '../core/widgets/notifications_button.dart';
import '../core/widgets/role_badge.dart';
import '../modules/applications/applications_module.dart';
import '../modules/auth/auth_landing_page.dart';
import '../modules/chat/chat_module.dart';
import '../modules/events/events_module.dart';
import '../modules/profile/profile_module.dart';
import '../modules/settings/organizer_settings_page.dart';
import 'module_registry.dart';

class VoluntainApp extends StatefulWidget {
  const VoluntainApp({super.key});

  @override
  State<VoluntainApp> createState() => _VoluntainAppState();
}

class _VoluntainAppState extends State<VoluntainApp> {
  final AppState _state = AppState();
  final AuthApiService _authApiService = AuthApiService();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        return MaterialApp(
          title: 'Voluntain',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF53B0EE),
              secondary: Color(0xFF9BEED3),
              surface: Color(0xCC0A224D),
              onPrimary: Color(0xFF041A36),
              onSecondary: Color(0xFF041A36),
              onSurface: Colors.white,
            ),
            scaffoldBackgroundColor: Colors.transparent,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: false,
            ),
            cardTheme: CardThemeData(
              color: const Color(0xCC0A224D),
              elevation: 0,
              shadowColor: const Color(0x66000000),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: const BorderSide(color: Color(0x6696DDF0)),
              ),
            ),
            drawerTheme: const DrawerThemeData(
              backgroundColor: Color(0xE60A224D),
              surfaceTintColor: Colors.transparent,
            ),
            listTileTheme: const ListTileThemeData(
              iconColor: Color(0xFFE8F7FF),
              textColor: Colors.white,
            ),
            dividerTheme: const DividerThemeData(color: Color(0x3DFFFFFF)),
            canvasColor: const Color(0xFF1A3159),
            popupMenuTheme: const PopupMenuThemeData(
              color: Color(0xFF1A3159),
              surfaceTintColor: Colors.transparent,
              textStyle: TextStyle(color: Colors.white),
            ),
            menuTheme: const MenuThemeData(
              style: MenuStyle(
                backgroundColor: WidgetStatePropertyAll(Color(0xFF1A3159)),
                surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFF243F6F).withValues(alpha: 0.92),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.always,
              labelStyle: const TextStyle(
                color: Color(0xFFD4EAFF),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              floatingLabelStyle: const TextStyle(
                color: Color(0xFFE7F7FF),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              hintStyle: const TextStyle(
                color: Color(0xBCE7F7FF),
                fontSize: 15,
              ),
              prefixIconColor: Color(0xFFD4EAFF),
              suffixIconColor: Color(0xFFD4EAFF),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0x709ED6F4)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0x709ED6F4)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFF8EE8D7),
                  width: 1.8,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFFF4A3A3),
                  width: 1.5,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFFF4A3A3),
                  width: 1.8,
                ),
              ),
            ),
            textTheme: const TextTheme(
              bodyMedium: TextStyle(color: Colors.white),
              bodyLarge: TextStyle(color: Colors.white),
              bodySmall: TextStyle(color: Color(0xFFE7F7FF)),
              titleMedium: TextStyle(color: Colors.white),
              titleLarge: TextStyle(color: Colors.white),
              headlineSmall: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            chipTheme: ChipThemeData(
              backgroundColor: const Color(0x3D9BEED3),
              selectedColor: const Color(0xFF9BEED3),
              side: const BorderSide(color: Color(0x559BEED3)),
              labelStyle: const TextStyle(color: Colors.white),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF9BEED3),
                foregroundColor: const Color(0xFF03213E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Color(0xAA9BEED3)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
          builder: (context, child) {
            return Stack(
              children: [
                const _AppBackground(),
                const Positioned.fill(child: _BackgroundBlurLayer()),
                child ?? const SizedBox.shrink(),
              ],
            );
          },
          home: _state.currentUser == null
              ? AuthLandingPage(
                  authApiService: _authApiService,
                  onAuthenticated: _state.setCurrentUser,
                )
              : DashboardScreen(state: _state, onLogout: _state.logout),
        );
      },
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.state,
    required this.onLogout,
  });

  final AppState state;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final AppUser user = state.currentUser!;

    if (user.role == AppRole.volunteer) {
      return EventsModule(state: state, showLogout: true, onLogout: onLogout);
    }
    if (user.role == AppRole.organizer) {
      return OrganizerHomeScreen(state: state, onLogout: onLogout);
    }

    final List<ModuleDefinition> modules = moduleRegistry(
      state,
    ).where((module) => module.isVisibleFor(user.role)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Voluntain'),
        actions: [
          NotificationsButton(state: state),
          RoleBadge(role: user.role),
          IconButton(
            tooltip: 'Выйти',
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Здравствуйте, ${user.name}',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Рейтинг: ${user.rating.toStringAsFixed(1)} • Подтверждённые часы: ${user.confirmedHours}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          for (final module in modules)
            Card(
              child: ListTile(
                leading: Icon(module.icon),
                title: Text(module.title),
                subtitle: Text(module.description),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => module.builder(context),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class OrganizerHomeScreen extends StatelessWidget {
  const OrganizerHomeScreen({
    super.key,
    required this.state,
    required this.onLogout,
  });

  final AppState state;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final AppUser user = state.currentUser!;
    final DateTime now = DateTime.now();
    final List<EventItem> activeEvents = state.events
        .where(
          (event) =>
              event.status == EventStatus.published ||
              event.status == EventStatus.inProgress,
        )
        .toList();
    final List<EventItem> upcomingEvents =
        state.events.where((event) => event.startAt.isAfter(now)).toList()
          ..sort((a, b) => a.startAt.compareTo(b.startAt));
    final int applicationsCount = state.applications.length;
    final int volunteersCount = activeEvents.fold<int>(
      0,
      (sum, event) => sum + event.currentParticipants,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Главная'),
        actions: [
          NotificationsButton(state: state),
          IconButton(
            tooltip: 'Выйти',
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      drawer: OrganizerMenuDrawer(
        state: state,
        onHome: () => goMenuHome(context),
        onEvents: () => openMenuPage(context, EventsModule(state: state)),
        onApplications: () =>
            openMenuPage(context, ApplicationsModule(state: state)),
        onChats: () => openMenuPage(context, ChatModule(state: state)),
        onProfile: () => openMenuPage(context, ProfileModule(state: state)),
        onSettings: () =>
            openMenuPage(context, OrganizerSettingsPage(state: state)),
        onLogout: onLogout,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Здравствуйте, ${user.name}',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () =>
                  _openPage(context, OrganizerCreateEventPage(state: state)),
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Создать мероприятие'),
            ),
          ),
          const SizedBox(height: 16),
          Text('Статистика', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.6,
            children: [
              _StatCard(
                title: 'Активные мероприятия',
                value: activeEvents.length.toString(),
                icon: Icons.event_available_outlined,
              ),
              _StatCard(
                title: 'Заявки',
                value: applicationsCount.toString(),
                icon: Icons.assignment_outlined,
              ),
              _StatCard(
                title: 'Волонтёры',
                value: volunteersCount.toString(),
                icon: Icons.groups_outlined,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Ближайшие мероприятия',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (upcomingEvents.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Ближайших мероприятий пока нет.'),
              ),
            ),
          for (final event in upcomingEvents.take(5))
            Card(
              child: ListTile(
                leading: Text(
                  event.imageEmoji,
                  style: const TextStyle(fontSize: 24),
                ),
                title: Text(event.title),
                subtitle: Text(
                  '${event.organizationName}\n'
                  '${event.startAt.day.toString().padLeft(2, '0')}.'
                  '${event.startAt.month.toString().padLeft(2, '0')}.'
                  '${event.startAt.year} '
                  '${event.startAt.hour.toString().padLeft(2, '0')}:'
                  '${event.startAt.minute.toString().padLeft(2, '0')}',
                ),
                isThreeLine: true,
                onTap: () => _openPage(
                  context,
                  EventDetailsPage(state: state, event: event),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _openPage(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon),
            const SizedBox(height: 6),
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 2),
            Text(title, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _AppBackground extends StatelessWidget {
  const _AppBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: const [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF081B4D), Color(0xFF041235)],
              ),
            ),
          ),
        ),
        _BackgroundOrb(
          alignment: Alignment(-0.92, -0.72),
          size: 126,
          colors: [Color(0xFF53B0EE), Color(0xFF78D3DD), Color(0xFF9BEED3)],
        ),
        _BackgroundOrb(
          alignment: Alignment(0.9, -0.92),
          size: 108,
          colors: [Color(0xFF53B0EE), Color(0xFF78D3DD), Color(0xFF9BEED3)],
        ),
        _BackgroundOrb(
          alignment: Alignment(0.96, -0.08),
          size: 84,
          colors: [Color(0xFF53B0EE), Color(0xFF78D3DD), Color(0xFF9BEED3)],
        ),
        _BackgroundOrb(
          alignment: Alignment(-0.98, 0.9),
          size: 120,
          colors: [Color(0xFF53B0EE), Color(0xFF78D3DD), Color(0xFF9BEED3)],
        ),
      ],
    );
  }
}

class _BackgroundOrb extends StatelessWidget {
  const _BackgroundOrb({
    required this.alignment,
    required this.size,
    required this.colors,
  });

  final Alignment alignment;
  final double size;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
      ),
    );
  }
}

class _BackgroundBlurLayer extends StatelessWidget {
  const _BackgroundBlurLayer();

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 2.2, sigmaY: 2.2),
        child: Container(color: const Color(0x0AFFFFFF)),
      ),
    );
  }
}
