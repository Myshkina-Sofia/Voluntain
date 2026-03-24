import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:mysql1/mysql1.dart';

import '../../config/app_config.dart';
import '../models/app_user.dart';
import '../models/domain_models.dart';

class AppDataApiException implements Exception {
  const AppDataApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AppDataSnapshot {
  const AppDataSnapshot({
    required this.events,
    required this.applications,
    required this.reviews,
  });

  final List<EventItem> events;
  final List<ApplicationItem> applications;
  final List<ReviewItem> reviews;
}

class AppDataApiService {
  static final Random _random = Random.secure();
  static const String _demoOwnerUserId = '00000000-0000-4000-8000-000000000001';
  static const String _demoOrganizationId =
      '00000000-0000-4000-8000-000000000002';

  Future<AppDataSnapshot> fetchSnapshot() async {
    final MySqlConnection connection = await _connect();
    try {
      final List<EventItem> events = await _fetchEvents(connection);
      final List<ApplicationItem> applications = await _fetchApplications(
        connection,
      );
      final List<ReviewItem> reviews = await _fetchReviews(connection);

      return AppDataSnapshot(
        events: events,
        applications: applications,
        reviews: reviews,
      );
    } on MySqlException catch (error) {
      throw AppDataApiException('Ошибка MySQL: ${error.message}');
    } catch (error) {
      throw AppDataApiException('Не удалось загрузить данные: $error');
    } finally {
      await connection.close();
    }
  }

  Future<void> updateVolunteerProfile({
    required AppUser user,
    required String name,
    required String email,
    required List<String> skills,
    required List<String> helpCategories,
  }) async {
    final MySqlConnection connection = await _connect();
    try {
      await connection.query(
        '''
        UPDATE users
        SET
          full_name = ?,
          email = ?,
          skills = ?,
          help_categories = ?
        WHERE id = uuid_to_bin_swapped(?)
        ''',
        [name, email, jsonEncode(skills), jsonEncode(helpCategories), user.id],
      );
    } on MySqlException catch (error) {
      throw AppDataApiException('Ошибка MySQL: ${error.message}');
    } catch (error) {
      throw AppDataApiException('Не удалось сохранить профиль: $error');
    } finally {
      await connection.close();
    }
  }

  Future<void> createEvent({
    required AppUser organizer,
    required EventItem event,
  }) async {
    final MySqlConnection connection = await _connect();
    try {
      final String organizationId = await _ensureOrganizerOrganization(
        connection,
        organizer,
        fallbackOrganizationName: event.organizationName,
      );

      await connection.query(
        '''
        INSERT INTO events (
          id,
          organization_id,
          created_by,
          title,
          short_description,
          full_description,
          purpose,
          city,
          address,
          category,
          participation_format,
          requirements,
          skills_needed,
          participant_limit,
          current_participants,
          status,
          starts_at,
          ends_at,
          latitude,
          longitude,
          organizer_contact,
          image_emoji,
          image_url,
          volunteer_instructions
        ) VALUES (
          uuid_to_bin_swapped(?),
          uuid_to_bin_swapped(?),
          uuid_to_bin_swapped(?),
          ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?
        )
        ON DUPLICATE KEY UPDATE
          title = VALUES(title),
          short_description = VALUES(short_description),
          full_description = VALUES(full_description),
          purpose = VALUES(purpose),
          city = VALUES(city),
          address = VALUES(address),
          category = VALUES(category),
          participation_format = VALUES(participation_format),
          requirements = VALUES(requirements),
          skills_needed = VALUES(skills_needed),
          participant_limit = VALUES(participant_limit),
          status = VALUES(status),
          starts_at = VALUES(starts_at),
          ends_at = VALUES(ends_at),
          latitude = VALUES(latitude),
          longitude = VALUES(longitude),
          organizer_contact = VALUES(organizer_contact),
          image_emoji = VALUES(image_emoji),
          image_url = VALUES(image_url),
          volunteer_instructions = VALUES(volunteer_instructions)
        ''',
        [
          event.id,
          organizationId,
          organizer.id,
          event.title,
          event.shortDescription,
          event.fullDescription,
          event.purpose,
          event.city,
          event.address,
          event.category,
          event.participationFormat,
          event.requirements,
          jsonEncode(event.skillsNeeded),
          event.participantLimit,
          event.currentParticipants,
          _eventStatusDbValue(event.status),
          event.startAt.toUtc(),
          event.endAt.toUtc(),
          event.latitude,
          event.longitude,
          event.organizerContact,
          event.imageEmoji,
          event.imageUrl,
          event.volunteerInstructions,
        ],
      );
    } on MySqlException catch (error) {
      throw AppDataApiException('Ошибка MySQL: ${error.message}');
    } catch (error) {
      throw AppDataApiException('Не удалось сохранить мероприятие: $error');
    } finally {
      await connection.close();
    }
  }

  Future<void> updateEvent(EventItem event) async {
    final MySqlConnection connection = await _connect();
    try {
      await connection.query(
        '''
        UPDATE events
        SET
          title = ?,
          short_description = ?,
          full_description = ?,
          city = ?,
          address = ?,
          category = ?,
          participation_format = ?,
          requirements = ?,
          skills_needed = ?,
          participant_limit = ?,
          starts_at = ?,
          ends_at = ?,
          latitude = ?,
          longitude = ?,
          image_emoji = ?,
          image_url = ?,
          volunteer_instructions = ?
        WHERE id = uuid_to_bin_swapped(?)
        ''',
        [
          event.title,
          event.shortDescription,
          event.fullDescription,
          event.city,
          event.address,
          event.category,
          event.participationFormat,
          event.requirements,
          jsonEncode(event.skillsNeeded),
          event.participantLimit,
          event.startAt.toUtc(),
          event.endAt.toUtc(),
          event.latitude,
          event.longitude,
          event.imageEmoji,
          event.imageUrl,
          event.volunteerInstructions,
          event.id,
        ],
      );
    } on MySqlException catch (error) {
      throw AppDataApiException('Ошибка MySQL: ${error.message}');
    } catch (error) {
      throw AppDataApiException('Не удалось обновить мероприятие: $error');
    } finally {
      await connection.close();
    }
  }

  Future<void> setEventStatus({
    required String eventId,
    required EventStatus status,
  }) async {
    final MySqlConnection connection = await _connect();
    try {
      await connection.query(
        'UPDATE events SET status = ? WHERE id = uuid_to_bin_swapped(?)',
        [_eventStatusDbValue(status), eventId],
      );
    } on MySqlException catch (error) {
      throw AppDataApiException('Ошибка MySQL: ${error.message}');
    } catch (error) {
      throw AppDataApiException(
        'Не удалось обновить статус мероприятия: $error',
      );
    } finally {
      await connection.close();
    }
  }

  Future<void> createApplication(ApplicationItem application) async {
    final MySqlConnection connection = await _connect();
    try {
      await connection.query(
        '''
        INSERT INTO applications (
          id,
          event_id,
          volunteer_id,
          volunteer_name,
          status,
          created_at
        ) VALUES (
          uuid_to_bin_swapped(?),
          uuid_to_bin_swapped(?),
          uuid_to_bin_swapped(?),
          ?,
          ?,
          ?
        )
        ON DUPLICATE KEY UPDATE
          volunteer_name = VALUES(volunteer_name),
          status = VALUES(status),
          status_updated_at = NULL
        ''',
        [
          application.id,
          application.eventId,
          application.volunteerId,
          application.volunteerName,
          _applicationStatusDbValue(application.status),
          application.appliedAt.toUtc(),
        ],
      );
    } on MySqlException catch (error) {
      throw AppDataApiException('Ошибка MySQL: ${error.message}');
    } catch (error) {
      throw AppDataApiException('Не удалось сохранить заявку: $error');
    } finally {
      await connection.close();
    }
  }

  Future<void> cancelApplication({
    required String eventId,
    required String volunteerId,
  }) async {
    final MySqlConnection connection = await _connect();
    try {
      await connection.query(
        '''
        DELETE FROM applications
        WHERE event_id = uuid_to_bin_swapped(?)
          AND volunteer_id = uuid_to_bin_swapped(?)
        ''',
        [eventId, volunteerId],
      );
    } on MySqlException catch (error) {
      throw AppDataApiException('Ошибка MySQL: ${error.message}');
    } catch (error) {
      throw AppDataApiException('Не удалось отменить заявку: $error');
    } finally {
      await connection.close();
    }
  }

  Future<void> setApplicationStatus({
    required String applicationId,
    required ApplicationStatus status,
    required String decidedByUserId,
  }) async {
    final MySqlConnection connection = await _connect();
    try {
      await connection.query(
        '''
        UPDATE applications
        SET
          status = ?,
          decided_by = uuid_to_bin_swapped(?),
          decided_at = ?,
          status_updated_at = ?
        WHERE id = uuid_to_bin_swapped(?)
        ''',
        [
          _applicationStatusDbValue(status),
          decidedByUserId,
          DateTime.now().toUtc(),
          DateTime.now().toUtc(),
          applicationId,
        ],
      );
    } on MySqlException catch (error) {
      throw AppDataApiException('Ошибка MySQL: ${error.message}');
    } catch (error) {
      throw AppDataApiException('Не удалось обновить статус заявки: $error');
    } finally {
      await connection.close();
    }
  }

  Future<void> upsertReview({
    required ReviewItem review,
    required String authorUserId,
  }) async {
    final MySqlConnection connection = await _connect();
    try {
      await connection.query(
        '''
        INSERT INTO reviews (
          id,
          event_id,
          author_id,
          author_name,
          rating,
          message,
          created_at
        ) VALUES (
          uuid_to_bin_swapped(?),
          uuid_to_bin_swapped(?),
          uuid_to_bin_swapped(?),
          ?,
          ?,
          ?,
          ?
        )
        ON DUPLICATE KEY UPDATE
          author_name = VALUES(author_name),
          rating = VALUES(rating),
          message = VALUES(message),
          created_at = VALUES(created_at)
        ''',
        [
          review.id,
          review.eventId,
          authorUserId,
          review.author,
          review.rating,
          review.message,
          review.createdAt.toUtc(),
        ],
      );
    } on MySqlException catch (error) {
      throw AppDataApiException('Ошибка MySQL: ${error.message}');
    } catch (error) {
      throw AppDataApiException('Не удалось сохранить отзыв: $error');
    } finally {
      await connection.close();
    }
  }

  Future<void> syncDemoEvents(List<EventItem> demoEvents) async {
    if (demoEvents.isEmpty) return;

    final MySqlConnection connection = await _connect();
    try {
      await _ensureDemoOwner(connection);
      await _ensureDemoOrganization(connection);
      for (final EventItem event in demoEvents) {
        await _upsertEventWithOwner(
          connection,
          event: event,
          organizationId: _demoOrganizationId,
          ownerUserId: _demoOwnerUserId,
        );
      }
    } on MySqlException catch (error) {
      throw AppDataApiException('Ошибка MySQL: ${error.message}');
    } catch (error) {
      throw AppDataApiException(
        'Не удалось синхронизировать демо-мероприятия: $error',
      );
    } finally {
      await connection.close();
    }
  }

  Future<List<EventItem>> _fetchEvents(MySqlConnection connection) async {
    final Results results = await connection.query('''
      SELECT
        ${_uuidExpr('e.id')} AS id,
        e.title,
        COALESCE(o.name, 'Организация') AS organization_name,
        COALESCE(e.short_description, '') AS short_description,
        COALESCE(e.full_description, '') AS full_description,
        COALESCE(e.purpose, '') AS purpose,
        COALESCE(e.address, '') AS address,
        COALESCE(e.city, '') AS city,
        COALESCE(e.category, '') AS category,
        COALESCE(e.participation_format, '') AS participation_format,
        COALESCE(e.requirements, '') AS requirements,
        COALESCE(e.skills_needed, JSON_ARRAY()) AS skills_needed,
        e.participant_limit,
        e.current_participants,
        e.status,
        e.starts_at,
        e.ends_at,
        e.latitude,
        e.longitude,
        COALESCE(e.organizer_contact, '') AS organizer_contact,
        COALESCE(e.image_emoji, '🤝') AS image_emoji,
        e.image_url,
        COALESCE(e.volunteer_instructions, '') AS volunteer_instructions
      FROM events e
      LEFT JOIN organizations o ON o.id = e.organization_id
      ORDER BY e.starts_at ASC, e.created_at DESC
      ''');

    return results.map<EventItem>((dynamic row) {
      final DateTime? startsAt = _dateValue(row['starts_at']);
      final DateTime? endsAt = _dateValue(row['ends_at']);
      final DateTime now = DateTime.now();
      final List<String> skills = _jsonStringList(row['skills_needed']);

      return EventItem(
        id: _stringValue(row['id']),
        title: _stringValue(row['title']),
        organizationName: _stringValue(row['organization_name']),
        shortDescription: _stringValue(row['short_description']),
        fullDescription: _stringValue(row['full_description']),
        purpose: _stringValue(row['purpose']),
        startAt: startsAt ?? now,
        endAt: endsAt ?? (startsAt ?? now).add(const Duration(hours: 2)),
        address: _stringValue(row['address']),
        city: _stringValue(row['city']),
        category: _stringValue(row['category']),
        participationFormat: _stringValue(row['participation_format']),
        requirements: _stringValue(row['requirements']),
        skillsNeeded: skills,
        participantLimit:
            int.tryParse(_stringValue(row['participant_limit'])) ?? 0,
        currentParticipants:
            int.tryParse(_stringValue(row['current_participants'])) ?? 0,
        status: _eventStatusFromDb(_stringValue(row['status'])),
        organizerContact: _stringValue(row['organizer_contact']),
        imageEmoji: _stringValue(row['image_emoji']).trim().isEmpty
            ? '🤝'
            : _stringValue(row['image_emoji']),
        imageUrl: _nullableStringValue(row['image_url']),
        latitude: _doubleValue(row['latitude']),
        longitude: _doubleValue(row['longitude']),
        volunteerInstructions: _stringValue(row['volunteer_instructions']),
      );
    }).toList();
  }

  Future<List<ApplicationItem>> _fetchApplications(
    MySqlConnection connection,
  ) async {
    final Results results = await connection.query('''
      SELECT
        ${_uuidExpr('a.id')} AS id,
        ${_uuidExpr('a.event_id')} AS event_id,
        ${_uuidExpr('a.volunteer_id')} AS volunteer_id,
        COALESCE(a.volunteer_name, u.full_name, 'Волонтер') AS volunteer_name,
        a.status,
        a.created_at,
        a.status_updated_at
      FROM applications a
      LEFT JOIN users u ON u.id = a.volunteer_id
      ORDER BY a.created_at DESC
      ''');

    return results.map<ApplicationItem>((dynamic row) {
      final DateTime appliedAt =
          _dateValue(row['created_at']) ?? DateTime.now();
      final DateTime? statusUpdatedAt = _dateValue(row['status_updated_at']);

      return ApplicationItem(
        id: _stringValue(row['id']),
        eventId: _stringValue(row['event_id']),
        volunteerId: _stringValue(row['volunteer_id']),
        volunteerName: _stringValue(row['volunteer_name']),
        status: _applicationStatusFromDb(_stringValue(row['status'])),
        appliedAt: appliedAt,
        statusUpdatedAt: statusUpdatedAt,
      );
    }).toList();
  }

  Future<List<ReviewItem>> _fetchReviews(MySqlConnection connection) async {
    final Results results = await connection.query('''
      SELECT
        ${_uuidExpr('r.id')} AS id,
        ${_uuidExpr('r.event_id')} AS event_id,
        COALESCE(r.author_name, u.full_name, 'Пользователь') AS author_name,
        COALESCE(r.message, '') AS message,
        r.rating,
        r.created_at
      FROM reviews r
      LEFT JOIN users u ON u.id = r.author_id
      WHERE r.event_id IS NOT NULL
      ORDER BY r.created_at DESC
      ''');

    return results.map<ReviewItem>((dynamic row) {
      return ReviewItem(
        id: _stringValue(row['id']),
        eventId: _stringValue(row['event_id']),
        author: _stringValue(row['author_name']),
        message: _stringValue(row['message']),
        rating: int.tryParse(_stringValue(row['rating'])) ?? 0,
        createdAt: _dateValue(row['created_at']) ?? DateTime.now(),
      );
    }).toList();
  }

  Future<String> _ensureOrganizerOrganization(
    MySqlConnection connection,
    AppUser organizer, {
    required String fallbackOrganizationName,
  }) async {
    final Results existing = await connection.query(
      '''
      SELECT ${_uuidExpr('id')} AS id
      FROM organizations
      WHERE owner_user_id = uuid_to_bin_swapped(?)
      LIMIT 1
      ''',
      [organizer.id],
    );

    if (existing.isNotEmpty) {
      return _stringValue(existing.first['id']);
    }

    final String organizationId = _newUuidV4();
    final String organizationName = organizer.name.trim().isNotEmpty
        ? organizer.name.trim()
        : fallbackOrganizationName;

    await connection.query(
      '''
      INSERT INTO organizations (
        id,
        name,
        description,
        city,
        contacts,
        owner_user_id,
        status
      ) VALUES (
        uuid_to_bin_swapped(?),
        ?,
        ?,
        ?,
        ?,
        uuid_to_bin_swapped(?),
        'verified'
      )
      ''',
      [
        organizationId,
        organizationName,
        'Организация создана автоматически из приложения.',
        'Екатеринбург',
        organizer.email,
        organizer.id,
      ],
    );

    return organizationId;
  }

  Future<void> _ensureDemoOwner(MySqlConnection connection) async {
    await connection.query(
      '''
      INSERT INTO users (
        id,
        role,
        email,
        password_hash,
        full_name,
        skills,
        help_categories,
        rating,
        confirmed_hours,
        is_blocked
      ) VALUES (
        uuid_to_bin_swapped(?),
        'organizer',
        ?,
        ?,
        ?,
        JSON_ARRAY(),
        JSON_ARRAY(),
        0,
        0,
        0
      )
      ON DUPLICATE KEY UPDATE
        full_name = VALUES(full_name),
        role = VALUES(role)
      ''',
      [
        _demoOwnerUserId,
        'demo-organizer@voluntain.app',
        'demo-local-password-hash',
        'Демо Организатор',
      ],
    );
  }

  Future<void> _ensureDemoOrganization(MySqlConnection connection) async {
    await connection.query(
      '''
      INSERT INTO organizations (
        id,
        name,
        description,
        city,
        contacts,
        owner_user_id,
        status
      ) VALUES (
        uuid_to_bin_swapped(?),
        ?,
        ?,
        ?,
        ?,
        uuid_to_bin_swapped(?),
        'verified'
      )
      ON DUPLICATE KEY UPDATE
        name = VALUES(name),
        description = VALUES(description),
        contacts = VALUES(contacts),
        status = VALUES(status)
      ''',
      [
        _demoOrganizationId,
        'Voluntain Demo',
        'Служебная организация для демо-мероприятий приложения.',
        'Екатеринбург',
        'demo-organizer@voluntain.app',
        _demoOwnerUserId,
      ],
    );
  }

  Future<void> _upsertEventWithOwner(
    MySqlConnection connection, {
    required EventItem event,
    required String organizationId,
    required String ownerUserId,
  }) async {
    await connection.query(
      '''
      INSERT INTO events (
        id,
        organization_id,
        created_by,
        title,
        short_description,
        full_description,
        purpose,
        city,
        address,
        category,
        participation_format,
        requirements,
        skills_needed,
        participant_limit,
        current_participants,
        status,
        starts_at,
        ends_at,
        latitude,
        longitude,
        organizer_contact,
        image_emoji,
        image_url,
        volunteer_instructions
      ) VALUES (
        uuid_to_bin_swapped(?),
        uuid_to_bin_swapped(?),
        uuid_to_bin_swapped(?),
        ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?
      )
      ON DUPLICATE KEY UPDATE
        title = VALUES(title),
        short_description = VALUES(short_description),
        full_description = VALUES(full_description),
        purpose = VALUES(purpose),
        city = VALUES(city),
        address = VALUES(address),
        category = VALUES(category),
        participation_format = VALUES(participation_format),
        requirements = VALUES(requirements),
        skills_needed = VALUES(skills_needed),
        participant_limit = VALUES(participant_limit),
        current_participants = VALUES(current_participants),
        status = VALUES(status),
        starts_at = VALUES(starts_at),
        ends_at = VALUES(ends_at),
        latitude = VALUES(latitude),
        longitude = VALUES(longitude),
        organizer_contact = VALUES(organizer_contact),
        image_emoji = VALUES(image_emoji),
        image_url = VALUES(image_url),
        volunteer_instructions = VALUES(volunteer_instructions)
      ''',
      [
        event.id,
        organizationId,
        ownerUserId,
        event.title,
        event.shortDescription,
        event.fullDescription,
        event.purpose,
        event.city,
        event.address,
        event.category,
        event.participationFormat,
        event.requirements,
        jsonEncode(event.skillsNeeded),
        event.participantLimit,
        event.currentParticipants,
        _eventStatusDbValue(event.status),
        event.startAt.toUtc(),
        event.endAt.toUtc(),
        event.latitude,
        event.longitude,
        event.organizerContact,
        event.imageEmoji,
        event.imageUrl,
        event.volunteerInstructions,
      ],
    );
  }

  Future<MySqlConnection> _connect() async {
    if (AppConfig.dbUser.isEmpty || AppConfig.dbPassword.isEmpty) {
      throw const AppDataApiException(
        'DB_USER и DB_PASSWORD не заданы. Передайте их через --dart-define.',
      );
    }

    final List<int> portsToTry = <int>{AppConfig.dbPort, 3306}.toList();
    final List<String> errors = <String>[];

    for (final int port in portsToTry) {
      try {
        return await MySqlConnection.connect(
          ConnectionSettings(
            host: AppConfig.dbHost,
            port: port,
            db: AppConfig.dbName,
            user: AppConfig.dbUser,
            password: AppConfig.dbPassword,
            timeout: const Duration(seconds: 20),
          ),
        );
      } on SocketException catch (error) {
        errors.add(
          '${AppConfig.dbHost}:$port -> SocketException: ${error.message}',
        );
      } on TimeoutException {
        errors.add('${AppConfig.dbHost}:$port -> TimeoutException');
      } on MySqlException catch (error) {
        errors.add('${AppConfig.dbHost}:$port -> MySQL: ${error.message}');
      } catch (error) {
        errors.add('${AppConfig.dbHost}:$port -> $error');
      }
    }

    throw AppDataApiException(
      'Не удалось подключиться к MySQL (${AppConfig.dbHost}). '
      'Проверены порты: ${portsToTry.join(', ')}. '
      'Детали: ${errors.join(' | ')}',
    );
  }

  static String _uuidExpr(String column) {
    return '''
    LOWER(CONCAT(
      SUBSTR(HEX($column), 9, 8), '-',
      SUBSTR(HEX($column), 5, 4), '-',
      SUBSTR(HEX($column), 1, 4), '-',
      SUBSTR(HEX($column), 17, 4), '-',
      SUBSTR(HEX($column), 21, 12)
    ))
    ''';
  }

  EventStatus _eventStatusFromDb(String value) {
    return switch (value) {
      'draft' => EventStatus.draft,
      'published' => EventStatus.published,
      'in_progress' => EventStatus.inProgress,
      'finished' => EventStatus.finished,
      'cancelled' => EventStatus.cancelled,
      _ => EventStatus.draft,
    };
  }

  String _eventStatusDbValue(EventStatus status) {
    return switch (status) {
      EventStatus.draft => 'draft',
      EventStatus.published => 'published',
      EventStatus.inProgress => 'in_progress',
      EventStatus.finished => 'finished',
      EventStatus.cancelled => 'cancelled',
    };
  }

  ApplicationStatus _applicationStatusFromDb(String value) {
    return switch (value) {
      'pending' => ApplicationStatus.pending,
      'approved' => ApplicationStatus.approved,
      'rejected' => ApplicationStatus.rejected,
      _ => ApplicationStatus.pending,
    };
  }

  String _applicationStatusDbValue(ApplicationStatus status) {
    return switch (status) {
      ApplicationStatus.pending => 'pending',
      ApplicationStatus.approved => 'approved',
      ApplicationStatus.rejected => 'rejected',
    };
  }

  List<String> _jsonStringList(dynamic value) {
    try {
      final String raw = _stringValue(value);
      if (raw.isEmpty) return <String>[];
      final dynamic decoded = jsonDecode(raw);
      if (decoded is! List) return <String>[];
      return decoded.map((item) => item.toString()).toList();
    } catch (_) {
      return <String>[];
    }
  }

  DateTime? _dateValue(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value.toLocal();
    return DateTime.tryParse(value.toString())?.toLocal();
  }

  double? _doubleValue(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  String? _nullableStringValue(dynamic value) {
    final String text = _stringValue(value).trim();
    return text.isEmpty ? null : text;
  }

  String _stringValue(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is List<int>) return utf8.decode(value, allowMalformed: true);
    return value.toString();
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
}
