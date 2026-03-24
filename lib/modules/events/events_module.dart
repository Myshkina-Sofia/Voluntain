import 'package:flutter/material.dart';

import '../../core/models/app_role.dart';
import '../../core/models/domain_models.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/app_drawers.dart';
import '../../core/widgets/notifications_button.dart';
import '../applications/applications_module.dart';
import '../applications/volunteer_applications_page.dart';
import '../chat/chat_module.dart';
import '../participations/volunteer_participations_page.dart';
import '../profile/profile_module.dart';
import '../settings/organizer_settings_page.dart';

class EventsModule extends StatelessWidget {
  const EventsModule({
    super.key,
    required this.state,
    this.showLogout = false,
    this.onLogout,
  });

  final AppState state;
  final bool showLogout;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    if (state.currentUser?.role == AppRole.organizer) {
      return _OrganizerEventsPage(state: state);
    }
    return _VolunteerEventsFeedPage(
      state: state,
      showLogout: showLogout,
      onLogout: onLogout,
    );
  }
}

class OrganizerCreateEventPage extends StatefulWidget {
  const OrganizerCreateEventPage({super.key, required this.state});

  final AppState state;

  @override
  State<OrganizerCreateEventPage> createState() =>
      _OrganizerCreateEventPageState();
}

class _OrganizerCreateEventPageState extends State<OrganizerCreateEventPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _category = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _latitude = TextEditingController();
  final TextEditingController _longitude = TextEditingController();
  final TextEditingController _places = TextEditingController(text: '20');
  final TextEditingController _requirements = TextEditingController();
  final TextEditingController _skills = TextEditingController();
  final TextEditingController _image = TextEditingController();
  final TextEditingController _instructions = TextEditingController();

  String _format = 'Очно';
  DateTime? _startAt;
  DateTime? _endAt;

  bool get _isOnlineFormat {
    const Set<String> onlineValues = <String>{'Онлайн', 'онлайн'};
    return onlineValues.contains(_format) ||
        _format.toLowerCase().contains('online');
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _category.dispose();
    _address.dispose();
    _latitude.dispose();
    _longitude.dispose();
    _places.dispose();
    _requirements.dispose();
    _skills.dispose();
    _image.dispose();
    _instructions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Создание мероприятия'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _handleBack,
        ),
        actions: [NotificationsButton(state: widget.state)],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(_title, 'Название', requiredField: true),
            _field(_description, 'Описание', maxLines: 4, requiredField: true),
            _field(_category, 'Категория', requiredField: true),
            DropdownButtonFormField<String>(
              initialValue: _format,
              decoration: const InputDecoration(
                labelText: 'Формат',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Очно', child: Text('Очно')),
                DropdownMenuItem(value: 'Онлайн', child: Text('Онлайн')),
                DropdownMenuItem(value: 'Гибрид', child: Text('Гибрид')),
              ],
              onChanged: (value) => setState(() => _format = value ?? 'Очно'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _pickDateTime(isStart: true),
              icon: const Icon(Icons.event_available_outlined),
              label: Text(
                _startAt == null
                    ? 'Дата начала'
                    : 'Начало: ${_date(_startAt!)} ${_time(_startAt!)}',
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _pickDateTime(isStart: false),
              icon: const Icon(Icons.event_busy_outlined),
              label: Text(
                _endAt == null
                    ? 'Дата окончания'
                    : 'Окончание: ${_date(_endAt!)} ${_time(_endAt!)}',
              ),
            ),
            const SizedBox(height: 12),
            if (!_isOnlineFormat) ...[
              _field(_address, 'Адрес', requiredField: true),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      _latitude,
                      'Геолокация: широта',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _field(
                      _longitude,
                      'Геолокация: долгота',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            _field(
              _places,
              'Количество мест',
              keyboardType: TextInputType.number,
              requiredField: true,
            ),
            _field(_requirements, 'Требования', maxLines: 3),
            _field(_skills, 'Необходимые навыки (через запятую)', maxLines: 2),
            _field(
              _image,
              'Изображение (URL)',
              keyboardType: TextInputType.url,
            ),
            _field(_instructions, 'Инструкции для волонтёров', maxLines: 4),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => _save(status: EventStatus.draft),
              child: const Text('Сохранить как черновик'),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => _save(status: EventStatus.published),
              child: const Text('Опубликовать'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _handleBack() {
    final NavigatorState navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    navigator.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => EventsModule(state: widget.state),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool requiredField = false,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: requiredField
            ? (value) => (value == null || value.trim().isEmpty)
                  ? 'Обязательное поле'
                  : null
            : null,
      ),
    );
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final DateTime now = DateTime.now();
    final DateTime initial = isStart
        ? (_startAt ?? now.add(const Duration(days: 1)))
        : (_endAt ?? (_startAt ?? now).add(const Duration(hours: 3)));
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 3650)),
    );
    if (date == null || !mounted) return;
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return;
    final DateTime selected = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (isStart) {
        _startAt = selected;
      } else {
        _endAt = selected;
      }
    });
  }

  void _save({required EventStatus status}) {
    if (!_formKey.currentState!.validate()) return;
    if (_startAt == null || _endAt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Укажите даты начала и окончания.')),
      );
      return;
    }
    if (_endAt!.isBefore(_startAt!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Дата окончания не может быть раньше начала.'),
        ),
      );
      return;
    }

    final List<String> skills = _skills.text
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
    final int places = int.tryParse(_places.text.trim()) ?? 1;
    final double? lat = _isOnlineFormat
        ? null
        : double.tryParse(_latitude.text.trim());
    final double? lon = _isOnlineFormat
        ? null
        : double.tryParse(_longitude.text.trim());
    final String address = _isOnlineFormat ? 'Онлайн' : _address.text;

    widget.state.createOrganizerEvent(
      title: _title.text,
      description: _description.text,
      category: _category.text,
      format: _format,
      startAt: _startAt!,
      endAt: _endAt!,
      address: address,
      latitude: lat,
      longitude: lon,
      participantLimit: places,
      requirements: _requirements.text,
      skillsNeeded: skills,
      imageUrl: _image.text,
      instructionsForVolunteers: _instructions.text,
      status: status,
    );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => EventsModule(state: widget.state),
      ),
      (route) => route.isFirst,
    );
  }
}

class _OrganizerEventsPage extends StatefulWidget {
  const _OrganizerEventsPage({required this.state});

  final AppState state;

  @override
  State<_OrganizerEventsPage> createState() => _OrganizerEventsPageState();
}

class _OrganizerEventsPageState extends State<_OrganizerEventsPage> {
  _OrganizerStatusFilter _filter = _OrganizerStatusFilter.all;

  @override
  Widget build(BuildContext context) {
    final List<EventItem> source = widget.state.eventsForCurrentOrganizer();
    final List<EventItem> events = source.where((event) {
      return switch (_filter) {
        _OrganizerStatusFilter.all => true,
        _OrganizerStatusFilter.draft => event.status == EventStatus.draft,
        _OrganizerStatusFilter.published =>
          event.status == EventStatus.published ||
              event.status == EventStatus.inProgress,
        _OrganizerStatusFilter.finished => event.status == EventStatus.finished,
        _OrganizerStatusFilter.cancelled =>
          event.status == EventStatus.cancelled,
      };
    }).toList()..sort((a, b) => b.startAt.compareTo(a.startAt));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои мероприятия'),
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
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => _openCreateEventPage(context),
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Создать мероприятие'),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<_OrganizerStatusFilter>(
            initialValue: _filter,
            decoration: const InputDecoration(
              labelText: 'Статус',
              border: OutlineInputBorder(),
            ),
            items: _OrganizerStatusFilter.values
                .map(
                  (item) =>
                      DropdownMenuItem(value: item, child: Text(item.label)),
                )
                .toList(),
            onChanged: (value) =>
                setState(() => _filter = value ?? _OrganizerStatusFilter.all),
          ),
          const SizedBox(height: 8),
          if (events.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Список мероприятий пуст.'),
              ),
            ),
          for (final event in events)
            Card(
              margin: const EdgeInsets.only(top: 12),
              child: InkWell(
                onTap: () => _openOrganizerEventPage(context, event),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Дата: ${_date(event.startAt)} ${_time(event.startAt)}',
                      ),
                      Text(
                        'Количество заявок: ${widget.state.applicationsCountForEvent(event.id)}',
                      ),
                      Text(
                        'Статус: ${_organizerEventStatusLabel(event.status)}',
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton(
                            onPressed: () =>
                                _openOrganizerEventPage(context, event),
                            child: const Text('Редактировать'),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      ApplicationsModule(state: widget.state),
                                ),
                              );
                            },
                            child: const Text('Посмотреть заявки'),
                          ),
                          PopupMenuButton<EventStatus>(
                            onSelected: (status) =>
                                widget.state.setEventStatus(event.id, status),
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: EventStatus.finished,
                                child: Text('Завершить'),
                              ),
                              PopupMenuItem(
                                value: EventStatus.cancelled,
                                child: Text('Отменить'),
                              ),
                            ],
                            child: const OutlinedButton(
                              onPressed: null,
                              child: Text('Завершить / отменить'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _openCreateEventPage(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrganizerCreateEventPage(state: widget.state),
      ),
    );
  }

  void _openOrganizerEventPage(BuildContext context, EventItem event) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrganizerEventPage(state: widget.state, event: event),
      ),
    );
  }
}

class OrganizerEventPage extends StatefulWidget {
  const OrganizerEventPage({
    super.key,
    required this.state,
    required this.event,
  });

  final AppState state;
  final EventItem event;

  @override
  State<OrganizerEventPage> createState() => _OrganizerEventPageState();
}

class _OrganizerEventPageState extends State<OrganizerEventPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _category;
  late final TextEditingController _address;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;
  late final TextEditingController _places;
  late final TextEditingController _requirements;
  late final TextEditingController _skills;
  late final TextEditingController _image;
  late final TextEditingController _instructions;
  late String _format;
  late DateTime _startAt;
  late DateTime _endAt;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    _title = TextEditingController(text: event.title);
    _description = TextEditingController(text: event.fullDescription);
    _category = TextEditingController(text: event.category);
    _address = TextEditingController(text: event.address);
    _latitude = TextEditingController(text: event.latitude?.toString() ?? '');
    _longitude = TextEditingController(text: event.longitude?.toString() ?? '');
    _places = TextEditingController(text: event.participantLimit.toString());
    _requirements = TextEditingController(text: event.requirements);
    _skills = TextEditingController(text: event.skillsNeeded.join(', '));
    _image = TextEditingController(text: event.imageUrl ?? '');
    _instructions = TextEditingController(text: event.volunteerInstructions);
    _format = event.participationFormat;
    _startAt = event.startAt;
    _endAt = event.endAt;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _category.dispose();
    _address.dispose();
    _latitude.dispose();
    _longitude.dispose();
    _places.dispose();
    _requirements.dispose();
    _skills.dispose();
    _image.dispose();
    _instructions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мероприятие'),
        leading: Navigator.of(context).canPop() ? const BackButton() : null,
        actions: [NotificationsButton(state: widget.state)],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(_title, 'Название', requiredField: true),
            _field(_description, 'Описание', maxLines: 4, requiredField: true),
            _field(_category, 'Категория', requiredField: true),
            DropdownButtonFormField<String>(
              initialValue: _format,
              decoration: const InputDecoration(
                labelText: 'Формат',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Очно', child: Text('Очно')),
                DropdownMenuItem(value: 'Онлайн', child: Text('Онлайн')),
                DropdownMenuItem(value: 'Гибрид', child: Text('Гибрид')),
              ],
              onChanged: (value) => setState(() => _format = value ?? 'Очно'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _pickDateTime(isStart: true),
              icon: const Icon(Icons.event_available_outlined),
              label: Text('Начало: ${_date(_startAt)} ${_time(_startAt)}'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _pickDateTime(isStart: false),
              icon: const Icon(Icons.event_busy_outlined),
              label: Text('Окончание: ${_date(_endAt)} ${_time(_endAt)}'),
            ),
            const SizedBox(height: 12),
            _field(_address, 'Адрес', requiredField: true),
            Row(
              children: [
                Expanded(
                  child: _field(
                    _latitude,
                    'Геолокация: широта',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _field(
                    _longitude,
                    'Геолокация: долгота',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
              ],
            ),
            _field(
              _places,
              'Количество мест',
              keyboardType: TextInputType.number,
              requiredField: true,
            ),
            _field(_requirements, 'Требования', maxLines: 3),
            _field(_skills, 'Необходимые навыки (через запятую)', maxLines: 2),
            _field(
              _image,
              'Изображение (URL)',
              keyboardType: TextInputType.url,
            ),
            _field(_instructions, 'Инструкции для волонтёров', maxLines: 4),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _save,
              child: const Text('Сохранить изменения'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool requiredField = false,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: requiredField
            ? (value) => (value == null || value.trim().isEmpty)
                  ? 'Обязательное поле'
                  : null
            : null,
      ),
    );
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final DateTime initial = isStart ? _startAt : _endAt;
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (date == null || !mounted) return;
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return;
    final DateTime value = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (isStart) {
        _startAt = value;
      } else {
        _endAt = value;
      }
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_endAt.isBefore(_startAt)) return;

    widget.state.updateOrganizerEvent(
      eventId: widget.event.id,
      title: _title.text,
      description: _description.text,
      category: _category.text,
      format: _format,
      startAt: _startAt,
      endAt: _endAt,
      address: _address.text,
      latitude: double.tryParse(_latitude.text.trim()),
      longitude: double.tryParse(_longitude.text.trim()),
      participantLimit:
          int.tryParse(_places.text.trim()) ?? widget.event.participantLimit,
      requirements: _requirements.text,
      skillsNeeded: _skills.text
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(),
      imageUrl: _image.text,
      instructionsForVolunteers: _instructions.text,
    );
    Navigator.of(context).pop();
  }
}

class _VolunteerEventsFeedPage extends StatefulWidget {
  const _VolunteerEventsFeedPage({
    required this.state,
    required this.showLogout,
    this.onLogout,
  });

  final AppState state;
  final bool showLogout;
  final VoidCallback? onLogout;

  @override
  State<_VolunteerEventsFeedPage> createState() =>
      _VolunteerEventsFeedPageState();
}

class _VolunteerEventsFeedPageState extends State<_VolunteerEventsFeedPage> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final bool _showTopLogout = false;
  final bool _showInlineFilters = false;
  String _selectedCategory = 'Все';
  _DateFilter _dateFilter = _DateFilter.any;
  double _maxDistanceKm = 50;

  @override
  void dispose() {
    _searchController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> categories = <String>{
      'Все',
      ...widget.state.events.map((e) => e.category),
    }.toList();
    final List<EventItem> events = _applyFilters(widget.state.events);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Лента мероприятий'),
        actions: [
          NotificationsButton(state: widget.state),
          if (widget.showLogout && _showTopLogout)
            IconButton(
              tooltip: 'Выйти',
              onPressed: widget.onLogout,
              icon: const Icon(Icons.logout),
            ),
        ],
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
        onLogout: widget.onLogout,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Поиск мероприятий',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: () => _openFiltersSheet(categories),
              child: const Icon(Icons.tune),
            ),
          ),
          if (_showInlineFilters) ...[
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Категория',
                border: OutlineInputBorder(),
              ),
              items: categories
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) =>
                  setState(() => _selectedCategory = value ?? 'Все'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<_DateFilter>(
              initialValue: _dateFilter,
              decoration: const InputDecoration(
                labelText: 'Дата',
                border: OutlineInputBorder(),
              ),
              items: _DateFilter.values
                  .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                  .toList(),
              onChanged: (value) =>
                  setState(() => _dateFilter = value ?? _DateFilter.any),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cityController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Город',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Text('Расстояние: до ${_maxDistanceKm.round()} км'),
            Slider(
              value: _maxDistanceKm,
              min: 1,
              max: 100,
              divisions: 99,
              onChanged: (value) => setState(() => _maxDistanceKm = value),
            ),
          ],
          if (events.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('По выбранным фильтрам мероприятий не найдено.'),
              ),
            ),
          for (final event in events)
            _EventCard(
              event: event,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        EventDetailsPage(state: widget.state, event: event),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  List<EventItem> _applyFilters(List<EventItem> source) {
    final DateTime now = DateTime.now();
    final String query = _searchController.text.trim().toLowerCase();
    final String city = _cityController.text.trim().toLowerCase();

    return source.where((event) {
      final bool isActual =
          event.status == EventStatus.published ||
          event.status == EventStatus.inProgress;
      if (!isActual) return false;
      if (query.isNotEmpty &&
          !event.title.toLowerCase().contains(query) &&
          !event.organizationName.toLowerCase().contains(query) &&
          !event.shortDescription.toLowerCase().contains(query)) {
        return false;
      }
      if (_selectedCategory != 'Все' && event.category != _selectedCategory) {
        return false;
      }
      if (city.isNotEmpty && !event.city.toLowerCase().contains(city)) {
        return false;
      }
      final bool dateOk = switch (_dateFilter) {
        _DateFilter.any => true,
        _DateFilter.today =>
          event.startAt.year == now.year &&
              event.startAt.month == now.month &&
              event.startAt.day == now.day,
        _DateFilter.thisWeek =>
          event.startAt.isAfter(now) &&
              event.startAt.isBefore(now.add(const Duration(days: 7))),
        _DateFilter.thisMonth =>
          event.startAt.year == now.year &&
              event.startAt.month == now.month &&
              event.startAt.isAfter(now),
      };
      if (!dateOk) return false;
      return (event.distanceKm ?? 0) <= _maxDistanceKm;
    }).toList();
  }

  Future<void> _openFiltersSheet(List<String> categories) async {
    String localCategory = _selectedCategory;
    _DateFilter localDateFilter = _dateFilter;
    final TextEditingController localCityController = TextEditingController(
      text: _cityController.text,
    );
    double localMaxDistanceKm = _maxDistanceKm;

    final bool? apply = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  16 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Фильтры',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: localCategory,
                      decoration: const InputDecoration(
                        labelText: 'Категория',
                        border: OutlineInputBorder(),
                      ),
                      items: categories
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                      onChanged: (value) {
                        setModalState(() => localCategory = value ?? 'Все');
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<_DateFilter>(
                      initialValue: localDateFilter,
                      decoration: const InputDecoration(
                        labelText: 'Дата',
                        border: OutlineInputBorder(),
                      ),
                      items: _DateFilter.values
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(e.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setModalState(
                          () => localDateFilter = value ?? _DateFilter.any,
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: localCityController,
                      decoration: const InputDecoration(
                        labelText: 'Город',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Расстояние: до ${localMaxDistanceKm.round()} км'),
                    Slider(
                      value: localMaxDistanceKm,
                      min: 1,
                      max: 100,
                      divisions: 99,
                      onChanged: (value) {
                        setModalState(() => localMaxDistanceKm = value);
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('Отмена'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const Text('Применить'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (apply == true && mounted) {
      setState(() {
        _selectedCategory = localCategory;
        _dateFilter = localDateFilter;
        _cityController.text = localCityController.text;
        _maxDistanceKm = localMaxDistanceKm;
      });
    }
    localCityController.dispose();
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event, required this.onTap});

  final EventItem event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool hasImage = (event.imageUrl ?? '').trim().isNotEmpty;
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: hasImage
                    ? Image.network(
                        event.imageUrl!,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _EventIcon(event: event),
                      )
                    : _EventIcon(event: event),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.organizationName,
                      style: const TextStyle(color: Color(0xFFE7F7FF)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      event.shortDescription,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Дата и время: ${_date(event.startAt)} ${_time(event.startAt)}',
                    ),
                    Text(
                      'Место проведения: ${event.address}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text('Свободных мест: ${event.availableSpots}'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventIcon extends StatelessWidget {
  const _EventIcon({required this.event});

  final EventItem event;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(event.imageEmoji, style: const TextStyle(fontSize: 32)),
    );
  }
}

// ignore: unused_element
class _EventDetailsPageLegacy extends StatelessWidget {
  const _EventDetailsPageLegacy({required this.state, required this.event});

  final AppState state;
  final EventItem event;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(event.title),
        actions: [NotificationsButton(state: state)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(event.fullDescription),
          const SizedBox(height: 12),
          Text('Адрес: ${event.address}'),
          Text('Формат: ${event.participationFormat}'),
          Text('Требования: ${event.requirements}'),
          if (event.volunteerInstructions.isNotEmpty)
            Text('Инструкции: ${event.volunteerInstructions}'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => state.applyToEvent(event.id),
            child: const Text('Откликнуться'),
          ),
        ],
      ),
    );
  }
}

class EventDetailsPage extends StatelessWidget {
  const EventDetailsPage({super.key, required this.state, required this.event});

  final AppState state;
  final EventItem event;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final List<ReviewItem> reviews = state.reviewsForEvent(event.id)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        final ApplicationItem? myApplication = state.applicationForCurrentUser(
          event.id,
        );
        final bool isVolunteer = state.currentUser?.role == AppRole.volunteer;
        final bool hasImage = (event.imageUrl ?? '').trim().isNotEmpty;
        final bool hasCoordinates =
            event.latitude != null && event.longitude != null;

        return Scaffold(
          appBar: AppBar(
            title: Text(event.title),
            actions: [NotificationsButton(state: state)],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: hasImage
                    ? Image.network(
                        event.imageUrl!,
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _EventHeroFallback(event: event);
                        },
                      )
                    : _EventHeroFallback(event: event),
              ),
              const SizedBox(height: 16),
              Text(
                event.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                event.organizationName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              _DetailsBlock(
                title: 'Полное описание',
                child: Text(event.fullDescription),
              ),
              _DetailsBlock(
                title: 'Цель мероприятия',
                child: Text(event.purpose),
              ),
              _DetailsBlock(
                title: 'Дата и время начала/окончания',
                child: Text(
                  'Начало: ${_date(event.startAt)} ${_time(event.startAt)}\n'
                  'Окончание: ${_date(event.endAt)} ${_time(event.endAt)}',
                ),
              ),
              _DetailsBlock(title: 'Адрес', child: Text(event.address)),
              _DetailsBlock(
                title: 'Формат участия',
                child: Text(event.participationFormat),
              ),
              _DetailsBlock(
                title: 'Требования к волонтёрам',
                child: Text(event.requirements),
              ),
              _DetailsBlock(
                title: 'Список нужных навыков',
                child: event.skillsNeeded.isEmpty
                    ? const Text('Навыки не указаны')
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final String skill in event.skillsNeeded)
                            Chip(label: Text(skill)),
                        ],
                      ),
              ),
              _DetailsBlock(
                title: 'Количество мест',
                child: Text('${event.participantLimit}'),
              ),
              _DetailsBlock(
                title: 'Сколько человек уже записалось',
                child: Text('${event.currentParticipants}'),
              ),
              if (isVolunteer) ...[
                if (myApplication != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      'Статус заявки: ${_applicationStatusLabel(myApplication.status)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (myApplication != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: OutlinedButton.icon(
                      onPressed: () {
                        state.cancelApplication(event.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Заявка отменена')),
                        );
                      },
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('Отменить заявку'),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: myApplication == null
                            ? () {
                                state.applyToEvent(event.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Заявка отправлена'),
                                  ),
                                );
                              }
                            : null,
                        child: Text(
                          myApplication == null
                              ? 'Откликнуться'
                              : 'Заявка отправлена',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          try {
                            final ChatThreadItem thread = state
                                .ensureThreadForEvent(event.id);
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ChatDialogPage(
                                  state: state,
                                  thread: thread,
                                ),
                              ),
                            );
                          } catch (_) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Не удалось открыть чат'),
                              ),
                            );
                          }
                        },
                        child: const Text(
                          'Написать организатору',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              _DetailsBlock(
                title: 'Отзывы на организацию',
                decorate: false,
                child: reviews.isEmpty
                    ? const Text('Пока нет отзывов')
                    : Column(
                        children: [
                          for (final ReviewItem review in reviews)
                            Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            review.author,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        _ReviewStars(rating: review.rating),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(review.message),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${_date(review.createdAt)} ${_time(review.createdAt)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
              if (hasCoordinates)
                _DetailsBlock(
                  title: 'Карта с местоположением',
                  decorate: false,
                  child: Container(
                    width: double.infinity,
                    height: 170,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                    ),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.map_outlined, size: 28),
                        const SizedBox(height: 10),
                        Text(
                          event.address,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Координаты: ${event.latitude!.toStringAsFixed(6)}, ${event.longitude!.toStringAsFixed(6)}',
                        ),
                      ],
                    ),
                  ),
                ),
              _DetailsBlock(
                title: 'Контакты организатора',
                child: Text(event.organizerContact),
              ),
              if (event.volunteerInstructions.isNotEmpty)
                _DetailsBlock(
                  title: 'Инструкции для волонтёров',
                  child: Text(event.volunteerInstructions),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _EventHeroFallback extends StatelessWidget {
  const _EventHeroFallback({required this.event});

  final EventItem event;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2AA9D8), Color(0xFF7FDCC5)],
        ),
      ),
      child: Text(event.imageEmoji, style: const TextStyle(fontSize: 72)),
    );
  }
}

class _DetailsBlock extends StatelessWidget {
  const _DetailsBlock({
    required this.title,
    required this.child,
    this.decorate = true,
  });

  final String title;
  final Widget child;
  final bool decorate;

  @override
  Widget build(BuildContext context) {
    final Widget content = decorate
        ? Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF243F6F).withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0x709ED6F4)),
            ),
            child: DefaultTextStyle.merge(
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                height: 1.35,
              ),
              child: child,
            ),
          )
        : child;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFFD4EAFF),
            ),
          ),
          const SizedBox(height: 6),
          content,
        ],
      ),
    );
  }
}

class _ReviewStars extends StatelessWidget {
  const _ReviewStars({required this.rating});

  final int rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(
        5,
        (index) => Icon(
          index < rating ? Icons.star : Icons.star_border,
          size: 16,
          color: const Color(0xFFFFC94D),
        ),
      ),
    );
  }
}

enum _DateFilter {
  any('Любая дата'),
  today('Сегодня'),
  thisWeek('Ближайшая неделя'),
  thisMonth('Этот месяц');

  const _DateFilter(this.label);
  final String label;
}

enum _OrganizerStatusFilter {
  all('Все'),
  draft('Черновики'),
  published('Опубликованные'),
  finished('Завершённые'),
  cancelled('Отменённые');

  const _OrganizerStatusFilter(this.label);
  final String label;
}

String _date(DateTime dateTime) {
  final String day = dateTime.day.toString().padLeft(2, '0');
  final String month = dateTime.month.toString().padLeft(2, '0');
  return '$day.$month.${dateTime.year}';
}

String _time(DateTime dateTime) {
  final String hour = dateTime.hour.toString().padLeft(2, '0');
  final String minute = dateTime.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

String _applicationStatusLabel(ApplicationStatus status) {
  return switch (status) {
    ApplicationStatus.pending => 'На рассмотрении',
    ApplicationStatus.approved => 'Принята',
    ApplicationStatus.rejected => 'Отклонена',
  };
}

String _organizerEventStatusLabel(EventStatus status) {
  return switch (status) {
    EventStatus.draft => 'Черновик',
    EventStatus.published => 'Опубликовано',
    EventStatus.inProgress => 'В процессе',
    EventStatus.finished => 'Завершено',
    EventStatus.cancelled => 'Отменено',
  };
}
