import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/app_role.dart';
import '../models/app_user.dart';
import '../models/domain_models.dart';
import '../services/app_data_api_service.dart';

class AppState extends ChangeNotifier {
  AppState({AppDataApiService? dataApiService})
    : _dataApiService = dataApiService ?? AppDataApiService();

  final AppDataApiService _dataApiService;
  static final Random _random = Random.secure();
  static const String _demoEventEcoCleanupId =
      '11111111-1111-4111-8111-111111111111';
  static const String _demoEventShelterId =
      '22222222-2222-4222-8222-222222222222';
  static const String _demoEventDigitalId =
      '33333333-3333-4333-8333-333333333333';
  static const String _demoEventAidId = '44444444-4444-4444-8444-444444444444';
  static const String _demoEventRunId = '55555555-5555-4555-8555-555555555555';
  static const String _demoEventTreesId =
      '66666666-6666-4666-8666-666666666666';
  static const Set<String> _demoEventIds = <String>{
    _demoEventEcoCleanupId,
    _demoEventShelterId,
    _demoEventDigitalId,
    _demoEventAidId,
    _demoEventRunId,
    _demoEventTreesId,
  };

  AppUser? _currentUser;

  final List<EventItem> _events = <EventItem>[
    EventItem(
      id: _demoEventEcoCleanupId,
      title: 'Городской эко-субботник',
      organizationName: 'ЭкоЕкатеринбург',
      shortDescription: 'Уборка набережной и сортировка отходов.',
      fullDescription:
          'Большой волонтерский выезд для очистки набережной с зонами раздельного сбора.',
      purpose: 'Сделать общественное пространство чище и безопаснее.',
      startAt: DateTime.now().add(const Duration(days: 2, hours: 3)),
      endAt: DateTime.now().add(const Duration(days: 2, hours: 8)),
      address: 'Екатеринбург, набережная Исети, у моста',
      city: 'Екатеринбург',
      category: 'Экология',
      participationFormat: 'Очно',
      requirements: 'Возраст 16+, удобная одежда и перчатки.',
      skillsNeeded: <String>['Командная работа', 'Организация пространства'],
      participantLimit: 40,
      currentParticipants: 27,
      status: EventStatus.published,
      organizerContact: 'organizer@voluntain.app',
      imageEmoji: '🌿',
      distanceKm: 4.2,
    ),
    EventItem(
      id: _demoEventShelterId,
      title: 'День в приюте животных',
      organizationName: 'Добрые лапы',
      shortDescription: 'Помощь с уходом и выгулом животных.',
      fullDescription:
          'Нужны волонтеры для ухода за животными в приюте и помощи сотрудникам.',
      purpose: 'Улучшить условия содержания животных в приюте.',
      startAt: DateTime.now().add(const Duration(days: 4, hours: 1)),
      endAt: DateTime.now().add(const Duration(days: 4, hours: 6)),
      address: 'Екатеринбург, ул. Лесная, 12',
      city: 'Екатеринбург',
      category: 'Животные',
      participationFormat: 'Очно',
      requirements: 'Без аллергии на шерсть, готовность к физнагрузке.',
      skillsNeeded: <String>['Ответственность', 'Забота о животных'],
      participantLimit: 20,
      currentParticipants: 13,
      status: EventStatus.published,
      organizerContact: 'organizer@voluntain.app',
      imageEmoji: '🐾',
      distanceKm: 8.7,
    ),
    EventItem(
      id: _demoEventDigitalId,
      title: 'Цифровая грамотность для старшего поколения',
      organizationName: 'Тепло онлайн',
      shortDescription: 'Обучение базовым цифровым навыкам.',
      fullDescription:
          'Практические мини-уроки по смартфону, госуслугам и безопасности в интернете.',
      purpose: 'Снизить цифровой барьер для пожилых людей.',
      startAt: DateTime.now().add(const Duration(days: 7, hours: 2)),
      endAt: DateTime.now().add(const Duration(days: 7, hours: 5)),
      address: 'Екатеринбург, ул. Малышева, 44',
      city: 'Екатеринбург',
      category: 'Образование',
      participationFormat: 'Гибрид',
      requirements: 'Уверенный пользователь смартфона и терпеливость.',
      skillsNeeded: <String>['Коммуникация', 'Базовая ИТ-грамотность'],
      participantLimit: 15,
      currentParticipants: 9,
      status: EventStatus.published,
      organizerContact: 'help@voluntain.app',
      imageEmoji: '💻',
      distanceKm: 2.1,
    ),
    EventItem(
      id: _demoEventAidId,
      title: 'Сбор гуманитарной помощи',
      organizationName: 'ЭкоЕкатеринбург',
      shortDescription: 'Сортировка и упаковка гуманитарной помощи.',
      fullDescription:
          'Волонтеры помогают сортировать наборы для адресной доставки.',
      purpose: 'Подготовить и передать необходимые вещи нуждающимся.',
      startAt: DateTime.now().subtract(const Duration(days: 12, hours: 6)),
      endAt: DateTime.now().subtract(const Duration(days: 12, hours: 1)),
      address: 'Екатеринбург, ул. Чапаева, 10',
      city: 'Екатеринбург',
      category: 'Социальная помощь',
      participationFormat: 'Очно',
      requirements: 'Внимательность и аккуратность.',
      skillsNeeded: <String>['Сортировка', 'Командная работа'],
      participantLimit: 35,
      currentParticipants: 35,
      status: EventStatus.finished,
      organizerContact: 'organizer@voluntain.app',
      imageEmoji: '📦',
      distanceKm: 5.4,
    ),
    EventItem(
      id: _demoEventRunId,
      title: 'Городской забег в поддержку НКО',
      organizationName: 'ЭкоЕкатеринбург',
      shortDescription: 'Помощь на маршруте: навигация, вода, регистрация.',
      fullDescription: 'Сопровождение участников забега и работа на точках.',
      purpose: 'Поддержать благотворительный спортивный фестиваль.',
      startAt: DateTime.now().subtract(const Duration(days: 25, hours: 5)),
      endAt: DateTime.now().subtract(const Duration(days: 25, hours: 1)),
      address: 'Екатеринбург, площадь 1905 года',
      city: 'Екатеринбург',
      category: 'Спорт',
      participationFormat: 'Очно',
      requirements: 'Пунктуальность и готовность работать на улице.',
      skillsNeeded: <String>['Координация', 'Коммуникация'],
      participantLimit: 50,
      currentParticipants: 47,
      status: EventStatus.finished,
      organizerContact: 'organizer@voluntain.app',
      imageEmoji: '🏃',
      distanceKm: 3.3,
    ),
    EventItem(
      id: _demoEventTreesId,
      title: 'Посадка деревьев в парке',
      organizationName: 'ЭкоЕкатеринбург',
      shortDescription: 'Акция отменена из-за погодных условий.',
      fullDescription:
          'Плановая акция перенесена из-за неблагоприятного прогноза.',
      purpose: 'Озеленение городской территории.',
      startAt: DateTime.now().add(const Duration(days: 10)),
      endAt: DateTime.now().add(const Duration(days: 10, hours: 3)),
      address: 'Екатеринбург, парк Маяковского',
      city: 'Екатеринбург',
      category: 'Экология',
      participationFormat: 'Очно',
      requirements: 'Нет.',
      skillsNeeded: const <String>[],
      participantLimit: 30,
      currentParticipants: 0,
      status: EventStatus.cancelled,
      organizerContact: 'organizer@voluntain.app',
      imageEmoji: '🌳',
      distanceKm: 6.1,
    ),
  ];

  final List<ApplicationItem> _applications = <ApplicationItem>[
    ApplicationItem(
      id: 'a1',
      eventId: _demoEventShelterId,
      volunteerId: 'u-volunteer',
      volunteerName: 'Анна Волонтер',
      status: ApplicationStatus.pending,
      appliedAt: DateTime.now().subtract(const Duration(days: 1)),
      statusUpdatedAt: null,
    ),
  ];

  final List<ReviewItem> _reviews = <ReviewItem>[
    ReviewItem(
      id: 'r1',
      eventId: _demoEventEcoCleanupId,
      author: 'Ольга',
      message: 'Отличная организация и понятные задачи.',
      rating: 5,
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
    ),
    ReviewItem(
      id: 'r2',
      eventId: _demoEventEcoCleanupId,
      author: 'Кирилл',
      message: 'Немного задержали старт, но в целом понравилось.',
      rating: 4,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    ReviewItem(
      id: 'r3',
      eventId: _demoEventShelterId,
      author: 'Марина',
      message: 'Очень теплая команда и реальная польза.',
      rating: 5,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  final List<ParticipationItem> _participations = <ParticipationItem>[
    ParticipationItem(
      id: 'p1',
      eventId: _demoEventAidId,
      volunteerId: 'u-volunteer',
      status: AttendanceStatus.attended,
      confirmedHours: 6,
    ),
    ParticipationItem(
      id: 'p2',
      eventId: _demoEventRunId,
      volunteerId: 'u-volunteer',
      status: AttendanceStatus.absent,
      confirmedHours: 0,
    ),
  ];

  final List<ChatThreadItem> _chatThreads = <ChatThreadItem>[
    ChatThreadItem(
      id: 't1',
      volunteerId: 'u-volunteer',
      volunteerName: 'Анна Волонтер',
      organizerId: 'u-organizer',
      organizerName: 'Илья Организатор',
      eventId: _demoEventEcoCleanupId,
      eventTitle: 'Городской эко-субботник',
      updatedAt: DateTime.now().subtract(const Duration(minutes: 20)),
    ),
  ];

  final List<ChatMessageItem> _chatMessages = <ChatMessageItem>[
    ChatMessageItem(
      id: 'm1',
      threadId: 't1',
      senderId: 'u-organizer',
      senderName: 'Илья Организатор',
      text: 'Здравствуйте! Сбор команды в 09:30 у главного входа.',
      createdAt: DateTime.now().subtract(const Duration(minutes: 19)),
    ),
    ChatMessageItem(
      id: 'm2',
      threadId: 't1',
      senderId: 'u-volunteer',
      senderName: 'Анна Волонтер',
      text: 'Добрый день! Подтверждаю, буду вовремя.',
      createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
    ),
  ];

  AppUser? get currentUser => _currentUser;
  List<EventItem> get events => List.unmodifiable(_events);
  List<ApplicationItem> get applications => List.unmodifiable(_applications);
  List<ReviewItem> get reviews => List.unmodifiable(_reviews);
  List<ParticipationItem> get participations =>
      List.unmodifiable(_participations);
  List<ChatThreadItem> get chatThreads => List.unmodifiable(_chatThreads);
  List<ChatMessageItem> get chatMessages => List.unmodifiable(_chatMessages);

  void setCurrentUser(AppUser user) {
    _currentUser = user;
    notifyListeners();
    _runPersistence('sync demo events', () {
      final List<EventItem> demoEvents = _events
          .where((event) => _demoEventIds.contains(event.id))
          .toList();
      return _dataApiService.syncDemoEvents(demoEvents);
    });
    _runPersistence('load snapshot', () async {
      final AppDataSnapshot snapshot = await _dataApiService.fetchSnapshot();
      bool hasChanges = false;

      hasChanges = _mergeEvents(snapshot.events) || hasChanges;
      hasChanges = _mergeApplications(snapshot.applications) || hasChanges;
      hasChanges = _mergeReviews(snapshot.reviews) || hasChanges;

      if (hasChanges) {
        notifyListeners();
      }
    });
  }

  void updateCurrentVolunteerProfile({
    required String name,
    required String email,
    required List<String> skills,
    required List<String> helpCategories,
  }) {
    final AppUser? user = _currentUser;
    if (user == null || user.role != AppRole.volunteer) return;

    final AppUser updated = user.copyWith(
      name: name.trim().isEmpty ? user.name : name.trim(),
      email: email.trim().isEmpty ? user.email : email.trim(),
      skills: List<String>.unmodifiable(skills),
      helpCategories: List<String>.unmodifiable(helpCategories),
    );
    _currentUser = updated;
    notifyListeners();

    if (_isUuid(updated.id)) {
      _runPersistence('save volunteer profile', () {
        return _dataApiService.updateVolunteerProfile(
          user: updated,
          name: updated.name,
          email: updated.email,
          skills: updated.skills,
          helpCategories: updated.helpCategories,
        );
      });
    }
  }

  void loginAsRole(AppRole role) {
    _currentUser = switch (role) {
      AppRole.volunteer => AppUser(
        id: 'u-volunteer',
        name: 'Анна Волонтер',
        email: 'volunteer@voluntain.app',
        role: role,
        skills: const <String>['Коммуникация', 'Первая помощь'],
        helpCategories: const <String>[
          'РЎРѕС†РёР°Р»СЊРЅР°СЏ РїРѕРјРѕС‰СЊ',
          'Р­РєРѕР»РѕРіРёСЏ',
        ],
        confirmedHours: 42,
        rating: 4.7,
      ),
      AppRole.organizer => AppUser(
        id: 'u-organizer',
        name: 'Илья Организатор',
        email: 'organizer@voluntain.app',
        role: role,
        skills: const <String>['Менеджмент', 'Планирование'],
        confirmedHours: 128,
        rating: 4.9,
      ),
      AppRole.admin => AppUser(
        id: 'u-admin',
        name: 'Светлана Админ',
        email: 'admin@voluntain.app',
        role: role,
        skills: const <String>['Модерация', 'Аналитика'],
        confirmedHours: 0,
        rating: 5.0,
      ),
    };
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  EventItem? eventById(String eventId) {
    for (final EventItem event in _events) {
      if (event.id == eventId) return event;
    }
    return null;
  }

  List<ReviewItem> reviewsForEvent(String eventId) {
    return _reviews.where((item) => item.eventId == eventId).toList();
  }

  bool hasReviewFromCurrentUser(String eventId) {
    final AppUser? user = _currentUser;
    if (user == null) return false;
    return _reviews.any(
      (item) => item.eventId == eventId && item.author == user.name,
    );
  }

  ReviewItem? reviewFromCurrentUser(String eventId) {
    final AppUser? user = _currentUser;
    if (user == null) return null;
    for (final ReviewItem item in _reviews) {
      if (item.eventId == eventId && item.author == user.name) return item;
    }
    return null;
  }

  void addReviewFromCurrentUser({
    required String eventId,
    required int rating,
    required String message,
  }) {
    final AppUser? user = _currentUser;
    if (user == null) return;

    final int existingIndex = _reviews.indexWhere(
      (item) => item.eventId == eventId && item.author == user.name,
    );

    final String currentId = existingIndex >= 0
        ? _reviews[existingIndex].id
        : _newUuidV4();
    final String reviewId = _isUuid(currentId) ? currentId : _newUuidV4();

    final ReviewItem review = ReviewItem(
      id: reviewId,
      eventId: eventId,
      author: user.name,
      message: message,
      rating: rating,
      createdAt: DateTime.now(),
    );

    if (existingIndex >= 0) {
      _reviews[existingIndex] = review;
    } else {
      _reviews.add(review);
    }
    notifyListeners();

    if (_isUuid(user.id) && _isUuid(eventId)) {
      _runPersistence('save review', () {
        return _dataApiService.upsertReview(
          review: review,
          authorUserId: user.id,
        );
      });
    }
  }

  List<ParticipationItem> participationsForCurrentUser() {
    final AppUser? user = _currentUser;
    if (user == null) return <ParticipationItem>[];
    return _participations
        .where((item) => item.volunteerId == user.id)
        .toList();
  }

  int totalConfirmedHoursForCurrentUser() {
    return participationsForCurrentUser().fold<int>(
      0,
      (sum, item) => sum + item.confirmedHours,
    );
  }

  int applicationsCountForEvent(String eventId) {
    return _applications.where((item) => item.eventId == eventId).length;
  }

  ApplicationItem? applicationForCurrentUser(String eventId) {
    final AppUser? user = _currentUser;
    if (user == null) return null;
    for (final ApplicationItem item in _applications) {
      if (item.eventId == eventId && item.volunteerId == user.id) return item;
    }
    return null;
  }

  bool hasApplied(String eventId, String volunteerName) {
    return _applications.any(
      (item) => item.eventId == eventId && item.volunteerName == volunteerName,
    );
  }

  void applyToEvent(String eventId) {
    final AppUser? user = _currentUser;
    if (user == null) return;
    if (applicationForCurrentUser(eventId) != null) return;

    final ApplicationItem application = ApplicationItem(
      id: _newUuidV4(),
      eventId: eventId,
      volunteerId: user.id,
      volunteerName: user.name,
      status: ApplicationStatus.pending,
      appliedAt: DateTime.now(),
    );
    _applications.add(application);
    notifyListeners();

    if (_isUuid(user.id) && _isUuid(eventId)) {
      _runPersistence('create application', () {
        return _dataApiService.createApplication(application);
      });
    }
  }

  void cancelApplication(String eventId) {
    final AppUser? user = _currentUser;
    if (user == null) return;
    _applications.removeWhere(
      (item) => item.eventId == eventId && item.volunteerId == user.id,
    );
    notifyListeners();

    if (_isUuid(user.id) && _isUuid(eventId)) {
      _runPersistence('cancel application', () {
        return _dataApiService.cancelApplication(
          eventId: eventId,
          volunteerId: user.id,
        );
      });
    }
  }

  void setApplicationStatus(String applicationId, ApplicationStatus status) {
    final int index = _applications.indexWhere(
      (item) => item.id == applicationId,
    );
    if (index < 0) return;
    final ApplicationItem updated = _applications[index].copyWith(
      status: status,
      statusUpdatedAt: DateTime.now(),
    );
    _applications[index] = updated;
    notifyListeners();

    final AppUser? user = _currentUser;
    if (user == null) return;
    if (!_isUuid(updated.id) || !_isUuid(user.id)) return;

    _runPersistence('update application status', () {
      return _dataApiService.setApplicationStatus(
        applicationId: updated.id,
        status: status,
        decidedByUserId: user.id,
      );
    });
  }

  int notificationsCountForCurrentUser() {
    return notificationsForCurrentUser().length;
  }

  List<AppNotificationItem> notificationsForCurrentUser() {
    final AppUser? user = _currentUser;
    if (user == null) return <AppNotificationItem>[];

    final List<AppNotificationItem> items = <AppNotificationItem>[
      ..._messageNotificationsForCurrentUser(user),
    ];

    if (user.role == AppRole.organizer) {
      items.addAll(_newApplicationsForOrganizer());
    }
    if (user.role == AppRole.volunteer) {
      items.addAll(_applicationStatusNotificationsForVolunteer(user));
    }

    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  List<EventItem> eventsForCurrentOrganizer() {
    final AppUser? user = _currentUser;
    if (user == null || user.role != AppRole.organizer) return <EventItem>[];
    return _events
        .where((event) => event.organizerContact == user.email)
        .toList();
  }

  void updateEventBasic({
    required String eventId,
    required String title,
    required DateTime startAt,
  }) {
    final int index = _events.indexWhere((event) => event.id == eventId);
    if (index < 0) return;
    final EventItem current = _events[index];
    final DateTime newEnd = startAt.add(
      current.endAt.difference(current.startAt),
    );
    final EventItem updated = current.copyWith(
      title: title.trim().isEmpty ? current.title : title.trim(),
      startAt: startAt,
      endAt: newEnd,
    );
    _events[index] = updated;
    notifyListeners();

    if (_isUuid(updated.id)) {
      _runPersistence('update event basics', () {
        return _dataApiService.updateEvent(updated);
      });
    }
  }

  void updateOrganizerEvent({
    required String eventId,
    required String title,
    required String description,
    required String category,
    required String format,
    required DateTime startAt,
    required DateTime endAt,
    required String address,
    required double? latitude,
    required double? longitude,
    required int participantLimit,
    required String requirements,
    required List<String> skillsNeeded,
    required String imageUrl,
    required String instructionsForVolunteers,
  }) {
    final int index = _events.indexWhere((event) => event.id == eventId);
    if (index < 0) return;
    final EventItem current = _events[index];
    final EventItem updated = current.copyWith(
      title: title.trim().isEmpty ? current.title : title.trim(),
      shortDescription: description.trim().isEmpty
          ? current.shortDescription
          : description.trim(),
      fullDescription: description.trim().isEmpty
          ? current.fullDescription
          : description.trim(),
      startAt: startAt,
      endAt: endAt,
      address: address.trim().isEmpty ? current.address : address.trim(),
      city: current.city,
      category: category.trim().isEmpty ? current.category : category.trim(),
      participationFormat: format.trim().isEmpty
          ? current.participationFormat
          : format.trim(),
      requirements: requirements.trim().isEmpty
          ? current.requirements
          : requirements.trim(),
      skillsNeeded: skillsNeeded,
      participantLimit: participantLimit < 1
          ? current.participantLimit
          : participantLimit,
      imageEmoji: imageUrl.trim().isEmpty ? current.imageEmoji : '🖼️',
      imageUrl: imageUrl.trim().isEmpty ? null : imageUrl.trim(),
      latitude: latitude,
      longitude: longitude,
      volunteerInstructions: instructionsForVolunteers.trim(),
    );
    _events[index] = updated;
    notifyListeners();

    if (_isUuid(updated.id)) {
      _runPersistence('update organizer event', () {
        return _dataApiService.updateEvent(updated);
      });
    }
  }

  void setEventStatus(String eventId, EventStatus status) {
    final int index = _events.indexWhere((event) => event.id == eventId);
    if (index < 0) return;
    final EventItem updated = _events[index].copyWith(status: status);
    _events[index] = updated;
    notifyListeners();

    if (_isUuid(updated.id)) {
      _runPersistence('set event status', () {
        return _dataApiService.setEventStatus(
          eventId: updated.id,
          status: status,
        );
      });
    }
  }

  void createOrganizerEvent({
    required String title,
    required String description,
    required String category,
    required String format,
    required DateTime startAt,
    required DateTime endAt,
    required String address,
    required double? latitude,
    required double? longitude,
    required int participantLimit,
    required String requirements,
    required List<String> skillsNeeded,
    required String imageUrl,
    required String instructionsForVolunteers,
    required EventStatus status,
  }) {
    final AppUser? user = _currentUser;
    if (user == null || user.role != AppRole.organizer) return;

    final List<EventItem> mine = eventsForCurrentOrganizer();
    final String organizationName = mine.isNotEmpty
        ? mine.first.organizationName
        : 'Моя организация';

    final EventItem created = EventItem(
      id: _newUuidV4(),
      title: title.trim().isEmpty ? 'Новое мероприятие' : title.trim(),
      organizationName: organizationName,
      shortDescription: description.trim(),
      fullDescription: description.trim(),
      purpose: 'Цель будет добавлена позже.',
      startAt: startAt,
      endAt: endAt,
      address: address.trim().isEmpty ? 'Адрес не указан' : address.trim(),
      city: 'Екатеринбург',
      category: category.trim().isEmpty ? 'Социальная помощь' : category.trim(),
      participationFormat: format.trim().isEmpty ? 'Очно' : format.trim(),
      requirements: requirements.trim().isEmpty
          ? 'Требования уточняются.'
          : requirements.trim(),
      skillsNeeded: skillsNeeded,
      participantLimit: participantLimit < 1 ? 1 : participantLimit,
      currentParticipants: 0,
      status: status,
      organizerContact: user.email,
      imageEmoji: imageUrl.trim().isEmpty ? '📌' : '🖼️',
      imageUrl: imageUrl.trim().isEmpty ? null : imageUrl.trim(),
      latitude: latitude,
      longitude: longitude,
      volunteerInstructions: instructionsForVolunteers.trim(),
    );
    _events.insert(0, created);
    notifyListeners();

    if (_isUuid(user.id)) {
      _runPersistence('create organizer event', () {
        return _dataApiService.createEvent(organizer: user, event: created);
      });
    }
  }

  void createOrganizerDraftEvent() {
    final DateTime start = DateTime.now().add(const Duration(days: 10));
    createOrganizerEvent(
      title: 'Новое мероприятие',
      description: 'Черновик мероприятия.',
      category: 'Социальная помощь',
      format: 'Очно',
      startAt: start,
      endAt: start.add(const Duration(hours: 3)),
      address: 'Адрес не указан',
      latitude: null,
      longitude: null,
      participantLimit: 20,
      requirements: 'Требования уточняются.',
      skillsNeeded: const <String>[],
      imageUrl: '',
      instructionsForVolunteers: '',
      status: EventStatus.draft,
    );
  }

  List<ChatThreadItem> threadsForCurrentUser() {
    final AppUser? user = _currentUser;
    if (user == null) return <ChatThreadItem>[];
    return _chatThreads.where((thread) {
      return thread.volunteerId == user.id || thread.organizerId == user.id;
    }).toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  List<ChatMessageItem> messagesForThread(String threadId) {
    return _chatMessages
        .where((message) => message.threadId == threadId)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  List<AppNotificationItem> _newApplicationsForOrganizer() {
    final Set<String> myEventIds = eventsForCurrentOrganizer()
        .map((event) => event.id)
        .toSet();
    final List<AppNotificationItem> result = <AppNotificationItem>[];

    for (final ApplicationItem application in _applications) {
      if (application.status != ApplicationStatus.pending) continue;
      if (!myEventIds.contains(application.eventId)) continue;
      final EventItem? event = eventById(application.eventId);
      if (event == null) continue;

      result.add(
        AppNotificationItem(
          id: 'new-application-${application.id}',
          type: AppNotificationType.newApplication,
          title: 'Новая заявка',
          body:
              '${application.volunteerName} отправил(а) заявку на "${event.title}"',
          createdAt: application.appliedAt,
          eventId: event.id,
        ),
      );
    }

    return result;
  }

  List<AppNotificationItem> _applicationStatusNotificationsForVolunteer(
    AppUser user,
  ) {
    final List<AppNotificationItem> result = <AppNotificationItem>[];

    for (final ApplicationItem application in _applications) {
      if (application.volunteerId != user.id) continue;
      if (application.status == ApplicationStatus.pending) continue;
      final EventItem? event = eventById(application.eventId);
      final String eventTitle = event?.title ?? 'Мероприятие';
      final DateTime createdAt =
          application.statusUpdatedAt ?? application.appliedAt;

      result.add(
        AppNotificationItem(
          id: 'application-status-${application.id}-${application.status.name}',
          type: AppNotificationType.applicationStatusChanged,
          title: 'Изменён статус заявки',
          body: '"$eventTitle": ${_applicationStatusLabel(application.status)}',
          createdAt: createdAt,
          eventId: application.eventId,
        ),
      );
    }

    return result;
  }

  List<AppNotificationItem> _messageNotificationsForCurrentUser(AppUser user) {
    final List<AppNotificationItem> result = <AppNotificationItem>[];
    final List<ChatThreadItem> threads = threadsForCurrentUser();

    for (final ChatThreadItem thread in threads) {
      final List<ChatMessageItem> incoming =
          _chatMessages
              .where((message) => message.threadId == thread.id)
              .where((message) => message.senderId != user.id)
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      if (incoming.isEmpty) continue;
      final ChatMessageItem latest = incoming.first;
      final String senderName = latest.senderName.trim().isEmpty
          ? (user.role == AppRole.organizer
                ? thread.volunteerName
                : thread.organizerName)
          : latest.senderName;

      result.add(
        AppNotificationItem(
          id: 'new-message-${thread.id}-${latest.id}',
          type: AppNotificationType.newMessage,
          title: 'Новое сообщение',
          body: '$senderName: ${latest.text}',
          createdAt: latest.createdAt,
          eventId: thread.eventId,
          threadId: thread.id,
        ),
      );
    }

    return result;
  }

  ChatThreadItem ensureThreadForEvent(String eventId) {
    final AppUser? user = _currentUser;
    if (user == null) {
      throw StateError('No current user');
    }

    final EventItem? event = eventById(eventId);
    if (event == null) {
      throw StateError('Event not found');
    }

    final ChatThreadItem? existing = _chatThreads
        .where((thread) => thread.eventId == eventId)
        .where((thread) {
          if (user.role == AppRole.organizer) {
            return thread.organizerId == user.id;
          }
          return thread.volunteerId == user.id;
        })
        .cast<ChatThreadItem?>()
        .firstWhere((thread) => thread != null, orElse: () => null);
    if (existing != null) return existing;

    final DateTime now = DateTime.now();
    final String organizerId = _organizerIdByContact(event.organizerContact);
    final String organizerName = _organizerNameByContact(
      event.organizerContact,
      fallback: event.organizationName,
    );

    final ChatThreadItem created = ChatThreadItem(
      id: 't${_chatThreads.length + 1}',
      volunteerId: user.role == AppRole.volunteer ? user.id : 'u-volunteer',
      volunteerName: user.role == AppRole.volunteer ? user.name : 'Волонтер',
      organizerId: user.role == AppRole.organizer ? user.id : organizerId,
      organizerName: user.role == AppRole.organizer ? user.name : organizerName,
      eventId: event.id,
      eventTitle: event.title,
      updatedAt: now,
    );

    _chatThreads.insert(0, created);
    notifyListeners();
    return created;
  }

  void sendMessageToThread({
    required String threadId,
    required String text,
    DateTime? sentAt,
  }) {
    final AppUser? user = _currentUser;
    final String trimmed = text.trim();
    if (user == null || trimmed.isEmpty) return;

    final DateTime now = (sentAt ?? DateTime.now()).toLocal();
    _chatMessages.add(
      ChatMessageItem(
        id: 'm${_chatMessages.length + 1}',
        threadId: threadId,
        senderId: user.id,
        senderName: user.name,
        text: trimmed,
        createdAt: now,
      ),
    );
    final int threadIndex = _chatThreads.indexWhere(
      (thread) => thread.id == threadId,
    );
    if (threadIndex >= 0) {
      final ChatThreadItem current = _chatThreads[threadIndex];
      _chatThreads[threadIndex] = ChatThreadItem(
        id: current.id,
        volunteerId: current.volunteerId,
        volunteerName: current.volunteerName,
        organizerId: current.organizerId,
        organizerName: current.organizerName,
        eventId: current.eventId,
        eventTitle: current.eventTitle,
        updatedAt: now,
      );
    }
    notifyListeners();
  }

  String _organizerIdByContact(String contact) {
    if (contact == 'organizer@voluntain.app') return 'u-organizer';
    return 'u-org-${contact.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}';
  }

  String _organizerNameByContact(String contact, {required String fallback}) {
    if (contact == 'organizer@voluntain.app') return 'Илья Организатор';
    return fallback;
  }

  void _runPersistence(String operation, Future<void> Function() action) {
    unawaited(() async {
      try {
        await action();
      } catch (error) {
        debugPrint('DB sync failed for "$operation": $error');
      }
    }());
  }

  bool _mergeEvents(List<EventItem> incoming) {
    bool changed = false;
    for (final EventItem dbEvent in incoming) {
      final int index = _events.indexWhere((item) => item.id == dbEvent.id);
      if (index >= 0) {
        _events[index] = dbEvent;
      } else {
        _events.add(dbEvent);
      }
      changed = true;
    }
    if (changed) {
      _events.sort((a, b) => a.startAt.compareTo(b.startAt));
    }
    return changed;
  }

  bool _mergeApplications(List<ApplicationItem> incoming) {
    bool changed = false;
    for (final ApplicationItem dbApplication in incoming) {
      final int index = _applications.indexWhere(
        (item) => item.id == dbApplication.id,
      );
      if (index >= 0) {
        _applications[index] = dbApplication;
      } else {
        _applications.add(dbApplication);
      }
      changed = true;
    }
    if (changed) {
      _applications.sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
    }
    return changed;
  }

  bool _mergeReviews(List<ReviewItem> incoming) {
    bool changed = false;
    for (final ReviewItem dbReview in incoming) {
      final int index = _reviews.indexWhere((item) => item.id == dbReview.id);
      if (index >= 0) {
        _reviews[index] = dbReview;
      } else {
        _reviews.add(dbReview);
      }
      changed = true;
    }
    if (changed) {
      _reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return changed;
  }

  bool _isUuid(String value) {
    return RegExp(
      r'^[0-9a-fA-F]{8}-'
      r'[0-9a-fA-F]{4}-'
      r'[0-9a-fA-F]{4}-'
      r'[0-9a-fA-F]{4}-'
      r'[0-9a-fA-F]{12}$',
    ).hasMatch(value);
  }

  String _newUuidV4() {
    final List<int> bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final String hex = bytes
        .map((int b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-'
        '${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-'
        '${hex.substring(20, 32)}';
  }

  String _applicationStatusLabel(ApplicationStatus status) {
    return switch (status) {
      ApplicationStatus.pending => 'на рассмотрении',
      ApplicationStatus.approved => 'принята',
      ApplicationStatus.rejected => 'отклонена',
    };
  }
}
