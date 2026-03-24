import 'package:flutter/material.dart';

import '../../core/models/app_role.dart';
import '../../core/models/domain_models.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/app_drawers.dart';
import '../../core/widgets/notifications_button.dart';
import '../applications/applications_module.dart';
import '../applications/volunteer_applications_page.dart';
import '../chat/chat_module.dart';
import '../events/events_module.dart';
import '../participations/volunteer_participations_page.dart';
import '../settings/organizer_settings_page.dart';

class ProfileModule extends StatefulWidget {
  const ProfileModule({super.key, required this.state});

  final AppState state;

  @override
  State<ProfileModule> createState() => _ProfileModuleState();
}

class _ProfileModuleState extends State<ProfileModule> {
  bool _isEditing = false;
  late final TextEditingController _fullNameController;
  late final TextEditingController _cityController;
  late final TextEditingController _bioController;
  late final TextEditingController _contactController;
  final Set<String> _selectedSkills = <String>{};
  final Set<String> _selectedHelpCategories = <String>{};

  final List<String> _availableSkills = <String>[
    'Коммуникация',
    'Первая помощь',
    'Организация мероприятий',
    'Работа с детьми',
    'Работа с пожилыми',
    'Экология',
    'Логистика',
    'Медиа и SMM',
  ];

  final List<String> _helpCategories = <String>[
    'Экология',
    'Животные',
    'Социальная помощь',
    'Образование',
  ];

  @override
  void initState() {
    super.initState();
    final user = widget.state.currentUser;
    _fullNameController = TextEditingController(text: user?.name ?? '');
    _cityController = TextEditingController(text: 'Екатеринбург');
    _bioController = TextEditingController(
      text: 'Активный волонтёр, люблю проекты с реальной пользой для города.',
    );
    _contactController = TextEditingController(text: user?.email ?? '');
    _selectedSkills
      ..clear()
      ..addAll(user?.skills ?? const <String>[]);
    _selectedHelpCategories
      ..clear()
      ..addAll(user?.helpCategories ?? const <String>[]);
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _cityController.dispose();
    _bioController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.state.currentUser!;
    if (user.role == AppRole.organizer) {
      return OrganizerProfilePage(state: widget.state);
    }
    if (user.role != AppRole.volunteer) {
      return _buildSimpleProfile(context, user);
    }

    final List<ParticipationItem> participations = widget.state
        .participationsForCurrentUser();
    final int completedCount = participations
        .where((p) => p.status == AttendanceStatus.attended)
        .length;
    final int totalHours = widget.state.totalConfirmedHoursForCurrentUser();
    final double avgRating = user.rating;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль'),
        automaticallyImplyLeading: false,
        leading: const DrawerMenuButton(),
        actions: [NotificationsButton(state: widget.state)],
      ),
      drawer: VolunteerMenuDrawer(
        state: widget.state,
        onHome: () => goMenuHome(context),
        onApplications: () => openMenuPage(
          context,
          VolunteerApplicationsPage(state: widget.state),
        ),
        onParticipations: () => openMenuPage(
          context,
          VolunteerParticipationsPage(state: widget.state),
        ),
        onChats: () => openMenuPage(context, ChatModule(state: widget.state)),
        onProfile: () =>
            openMenuPage(context, ProfileModule(state: widget.state)),
        onLogout: widget.state.logout,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 44,
                  child: Icon(Icons.person, size: 42),
                ),
                const SizedBox(height: 10),
                Text(
                  _fullNameController.text,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _editableField(label: 'ФИО', controller: _fullNameController),
                  _editableField(label: 'Город', controller: _cityController),
                  _editableField(
                    label: 'Краткая информация о себе',
                    controller: _bioController,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Навыки',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  _buildSelectableChips(
                    options: _availableSkills,
                    selectedItems: _selectedSkills,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Интересующие категории помощи',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  _buildSelectableChips(
                    options: _helpCategories,
                    selectedItems: _selectedHelpCategories,
                  ),
                  const SizedBox(height: 10),
                  _editableField(
                    label: 'Контактные данные',
                    controller: _contactController,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Статистика',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text('Количество участий: $completedCount'),
                  Text('Количество часов: $totalHours'),
                  Text(
                    'Средний рейтинг от организаторов: ${avgRating.toStringAsFixed(1)}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              if (_isEditing) {
                _saveVolunteerProfile();
                setState(() => _isEditing = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Профиль сохранён.')),
                );
                /*
                  const SnackBar(content: Text('Профиль сохранён.')),
                );
                */
                return;
              }
              setState(() => _isEditing = true);
              /*
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Профиль сохранён.')),
                );
              */
            },
            icon: Icon(_isEditing ? Icons.save_outlined : Icons.edit_outlined),
            label: Text(
              _isEditing ? 'Сохранить профиль' : 'Редактировать профиль',
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      VolunteerParticipationsPage(state: widget.state),
                ),
              );
            },
            icon: const Icon(Icons.history),
            label: const Text('История участия'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Настройки'),
                  content: const Text(
                    'Раздел настроек профиля будет расширен.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('ОК'),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.settings_outlined),
            label: const Text('Настройки'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
              widget.state.logout();
            },
            icon: const Icon(Icons.logout),
            label: const Text('Выйти'),
          ),
        ],
      ),
    );
  }

  void _saveVolunteerProfile() {
    final List<String> selectedSkills = _orderedSelection(
      options: _availableSkills,
      selected: _selectedSkills,
    );
    final List<String> selectedHelpCategories = _orderedSelection(
      options: _helpCategories,
      selected: _selectedHelpCategories,
    );

    widget.state.updateCurrentVolunteerProfile(
      name: _fullNameController.text,
      email: _contactController.text,
      skills: selectedSkills,
      helpCategories: selectedHelpCategories,
    );
  }

  List<String> _orderedSelection({
    required List<String> options,
    required Set<String> selected,
  }) {
    final List<String> ordered = options
        .where((item) => selected.contains(item))
        .toList(growable: true);
    ordered.addAll(selected.where((item) => !options.contains(item)));
    return ordered;
  }

  Widget _buildSelectableChips({
    required List<String> options,
    required Set<String> selectedItems,
  }) {
    final List<String> chipOptions = <String>{
      ...options,
      ...selectedItems,
    }.toList();

    if (_isEditing) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: chipOptions
            .map(
              (item) => FilterChip(
                label: Text(item),
                selected: selectedItems.contains(item),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      selectedItems.add(item);
                    } else {
                      selectedItems.remove(item);
                    }
                  });
                },
              ),
            )
            .toList(),
      );
    }

    final List<String> displayItems = _orderedSelection(
      options: chipOptions,
      selected: selectedItems,
    );
    if (displayItems.isEmpty) {
      return const Text('Не выбрано');
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: displayItems.map((item) => Chip(label: Text(item))).toList(),
    );
  }

  Widget _editableField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    if (_isEditing) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFFE7F7FF),
            ),
          ),
          const SizedBox(height: 4),
          Text(controller.text),
        ],
      ),
    );
  }

  Widget _buildSimpleProfile(BuildContext context, dynamic user) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль'),
        automaticallyImplyLeading: false,
        leading: const DrawerMenuButton(),
        actions: [NotificationsButton(state: widget.state)],
      ),
      drawer: OrganizerMenuDrawer(
        state: widget.state,
        onHome: () => goMenuHome(context),
        onEvents: () =>
            openMenuPage(context, EventsModule(state: widget.state)),
        onApplications: () =>
            openMenuPage(context, ApplicationsModule(state: widget.state)),
        onChats: () => openMenuPage(context, ChatModule(state: widget.state)),
        onProfile: () =>
            openMenuPage(context, ProfileModule(state: widget.state)),
        onSettings: () =>
            openMenuPage(context, OrganizerSettingsPage(state: widget.state)),
        onLogout: widget.state.logout,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Пользователь: ${user.name}'),
                Text('Email: ${user.email}'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OrganizerProfilePage extends StatefulWidget {
  const OrganizerProfilePage({super.key, required this.state});

  final AppState state;

  @override
  State<OrganizerProfilePage> createState() => _OrganizerProfilePageState();
}

class _OrganizerProfilePageState extends State<OrganizerProfilePage> {
  bool _isEditing = false;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _cityController;
  late final TextEditingController _contactsController;
  late final TextEditingController _siteController;
  late final TextEditingController _socialController;
  late final TextEditingController _verificationController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: 'ЭкоЕкатеринбург');
    _descriptionController = TextEditingController(
      text:
          'Некоммерческая организация, которая развивает экологические и '
          'городские волонтёрские инициативы.',
    );
    _cityController = TextEditingController(text: 'Екатеринбург');
    _contactsController = TextEditingController(
      text: widget.state.currentUser!.email,
    );
    _siteController = TextEditingController(text: 'https://ecoekb.ru');
    _socialController = TextEditingController(text: '@ecoe_kb • vk.com/ecoekb');
    _verificationController = TextEditingController(text: 'Верифицирована');

    final List<EventItem> myEvents = widget.state.eventsForCurrentOrganizer();
    if (myEvents.isNotEmpty) {
      final EventItem firstEvent = myEvents.first;
      _nameController.text = firstEvent.organizationName;
      _cityController.text = firstEvent.city;
      _descriptionController.text = firstEvent.purpose.isNotEmpty
          ? firstEvent.purpose
          : firstEvent.fullDescription;
      if (_contactsController.text.trim().isEmpty) {
        _contactsController.text = firstEvent.organizerContact;
      }
    } else {
      _nameController.text = 'Моя организация';
      _cityController.text = 'Не указан';
      _descriptionController.text =
          'Добавьте первое мероприятие, чтобы заполнить профиль организации.';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    _contactsController.dispose();
    _siteController.dispose();
    _socialController.dispose();
    _verificationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<EventItem> organizationEvents = widget.state.events
        .where(
          (event) =>
              event.organizationName == 'ЭкоЕкатеринбург' ||
              event.organizationName == 'Добрые лапы',
        )
        .toList();
    organizationEvents
      ..clear()
      ..addAll(widget.state.eventsForCurrentOrganizer());
    final double organizationRating = _calculateOrganizationRating(
      widget.state.reviews,
      organizationEvents,
    );
    final int organizationReviewsCount = _organizationReviewsCount(
      widget.state.reviews,
      organizationEvents,
    );
    final String organizationRatingText = organizationReviewsCount == 0
        ? 'Отзывов нет'
        : organizationRating.toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль организации'),
        automaticallyImplyLeading: false,
        leading: const DrawerMenuButton(),
        actions: [NotificationsButton(state: widget.state)],
      ),
      drawer: OrganizerMenuDrawer(
        state: widget.state,
        onHome: () => goMenuHome(context),
        onEvents: () =>
            openMenuPage(context, EventsModule(state: widget.state)),
        onApplications: () =>
            openMenuPage(context, ApplicationsModule(state: widget.state)),
        onChats: () => openMenuPage(context, ChatModule(state: widget.state)),
        onProfile: () =>
            openMenuPage(context, ProfileModule(state: widget.state)),
        onSettings: () =>
            openMenuPage(context, OrganizerSettingsPage(state: widget.state)),
        onLogout: widget.state.logout,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 42,
                  child: Icon(Icons.apartment, size: 40),
                ),
                const SizedBox(height: 10),
                _editableLine(
                  controller: _nameController,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Chip(
                  avatar: const Icon(Icons.verified, size: 18),
                  label: Text('Статус: ${_verificationController.text}'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Описание',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  _editableMultiline(
                    controller: _descriptionController,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 12),
                  _editableInfoRow('Город', _cityController),
                  _editableInfoRow('Контакты', _contactsController),
                  _editableInfoRow('Сайт', _siteController),
                  _editableInfoRow('Соцсети', _socialController),
                  _editableInfoRow(
                    'Статус верификации',
                    _verificationController,
                  ),
                  _infoRow('Рейтинг по отзывам', organizationRatingText),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Мероприятия организации',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => OrganizerEventsPage(
                                state: widget.state,
                                title: 'Мои мероприятия',
                                events: organizationEvents,
                              ),
                            ),
                          );
                        },
                        child: const Text('Открыть все'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (organizationEvents.isEmpty)
                    const Text('У организации пока нет мероприятий.'),
                  for (final event in organizationEvents.take(3))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Text(
                        event.imageEmoji,
                        style: const TextStyle(fontSize: 22),
                      ),
                      title: Text(event.title),
                      subtitle: Text(event.category),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => EventDetailsPage(
                              state: widget.state,
                              event: event,
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              setState(() => _isEditing = !_isEditing);
              if (!_isEditing) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Профиль организации сохранён.'),
                  ),
                );
              }
            },
            icon: Icon(_isEditing ? Icons.save_outlined : Icons.edit_outlined),
            label: Text(
              _isEditing ? 'Сохранить профиль' : 'Редактировать профиль',
            ),
          ),
        ],
      ),
    );
  }

  double _calculateOrganizationRating(
    List<ReviewItem> reviews,
    List<EventItem> events,
  ) {
    if (events.isEmpty) return 0;
    final Set<String> eventIds = events.map((event) => event.id).toSet();
    final List<ReviewItem> orgReviews = reviews
        .where((review) => eventIds.contains(review.eventId))
        .toList();
    if (orgReviews.isEmpty) return 0;
    final int sum = orgReviews.fold<int>(
      0,
      (acc, review) => acc + review.rating,
    );
    return sum / orgReviews.length;
  }

  int _organizationReviewsCount(
    List<ReviewItem> reviews,
    List<EventItem> events,
  ) {
    if (events.isEmpty) return 0;
    final Set<String> eventIds = events.map((event) => event.id).toSet();
    return reviews.where((review) => eventIds.contains(review.eventId)).length;
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFFE7F7FF),
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _editableInfoRow(String label, TextEditingController controller) {
    if (_isEditing) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
        ),
      );
    }
    return _infoRow(label, controller.text);
  }

  Widget _editableLine({
    required TextEditingController controller,
    TextStyle? style,
  }) {
    if (_isEditing) {
      return TextField(
        controller: controller,
        textAlign: TextAlign.center,
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          isDense: true,
        ),
      );
    }
    return Text(controller.text, style: style);
  }

  Widget _editableMultiline({
    required TextEditingController controller,
    int maxLines = 3,
  }) {
    if (_isEditing) {
      return TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: const InputDecoration(border: OutlineInputBorder()),
      );
    }
    return Text(controller.text);
  }
}

class OrganizerEventsPage extends StatelessWidget {
  const OrganizerEventsPage({
    super.key,
    required this.state,
    required this.title,
    required this.events,
  });

  final AppState state;
  final String title;
  final List<EventItem> events;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [NotificationsButton(state: state)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (events.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Список мероприятий пуст.'),
              ),
            ),
          for (final event in events)
            Card(
              child: ListTile(
                leading: Text(
                  event.imageEmoji,
                  style: const TextStyle(fontSize: 24),
                ),
                title: Text(event.title),
                subtitle: Text(
                  '${event.category} • ${event.city}\n'
                  '${event.startAt.day.toString().padLeft(2, '0')}.'
                  '${event.startAt.month.toString().padLeft(2, '0')}.'
                  '${event.startAt.year}',
                ),
                isThreeLine: true,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          EventDetailsPage(state: state, event: event),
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
