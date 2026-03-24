enum EventStatus { draft, published, inProgress, finished, cancelled }

enum ApplicationStatus { pending, approved, rejected }

enum AttendanceStatus { pending, attended, absent }

enum AppNotificationType { newApplication, applicationStatusChanged, newMessage }

class EventItem {
  EventItem({
    required this.id,
    required this.title,
    required this.organizationName,
    required this.shortDescription,
    required this.fullDescription,
    required this.purpose,
    required this.startAt,
    required this.endAt,
    required this.address,
    required this.city,
    required this.category,
    required this.participationFormat,
    required this.requirements,
    required this.skillsNeeded,
    required this.participantLimit,
    required this.currentParticipants,
    required this.status,
    required this.organizerContact,
    this.imageEmoji = '🤝',
    this.imageUrl,
    this.latitude,
    this.longitude,
    this.volunteerInstructions = '',
    this.distanceKm,
  });

  final String id;
  final String title;
  final String organizationName;
  final String shortDescription;
  final String fullDescription;
  final String purpose;
  final DateTime startAt;
  final DateTime endAt;
  final String address;
  final String city;
  final String category;
  final String participationFormat;
  final String requirements;
  final List<String> skillsNeeded;
  final int participantLimit;
  final int currentParticipants;
  final EventStatus status;
  final String organizerContact;
  final String imageEmoji;
  final String? imageUrl;
  final double? latitude;
  final double? longitude;
  final String volunteerInstructions;
  final double? distanceKm;

  int get availableSpots => participantLimit - currentParticipants;

  EventItem copyWith({
    String? title,
    String? shortDescription,
    String? fullDescription,
    String? purpose,
    DateTime? startAt,
    DateTime? endAt,
    String? address,
    String? city,
    String? category,
    String? participationFormat,
    String? requirements,
    List<String>? skillsNeeded,
    int? participantLimit,
    EventStatus? status,
    String? imageEmoji,
    String? imageUrl,
    double? latitude,
    double? longitude,
    String? volunteerInstructions,
  }) {
    return EventItem(
      id: id,
      title: title ?? this.title,
      organizationName: organizationName,
      shortDescription: shortDescription ?? this.shortDescription,
      fullDescription: fullDescription ?? this.fullDescription,
      purpose: purpose ?? this.purpose,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      address: address ?? this.address,
      city: city ?? this.city,
      category: category ?? this.category,
      participationFormat: participationFormat ?? this.participationFormat,
      requirements: requirements ?? this.requirements,
      skillsNeeded: skillsNeeded ?? this.skillsNeeded,
      participantLimit: participantLimit ?? this.participantLimit,
      currentParticipants: currentParticipants,
      status: status ?? this.status,
      organizerContact: organizerContact,
      imageEmoji: imageEmoji ?? this.imageEmoji,
      imageUrl: imageUrl ?? this.imageUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      volunteerInstructions:
          volunteerInstructions ?? this.volunteerInstructions,
      distanceKm: distanceKm,
    );
  }
}

class ApplicationItem {
  ApplicationItem({
    required this.id,
    required this.eventId,
    required this.volunteerId,
    required this.volunteerName,
    required this.status,
    required this.appliedAt,
    this.statusUpdatedAt,
  });

  final String id;
  final String eventId;
  final String volunteerId;
  final String volunteerName;
  final ApplicationStatus status;
  final DateTime appliedAt;
  final DateTime? statusUpdatedAt;

  ApplicationItem copyWith({
    ApplicationStatus? status,
    DateTime? statusUpdatedAt,
  }) {
    return ApplicationItem(
      id: id,
      eventId: eventId,
      volunteerId: volunteerId,
      volunteerName: volunteerName,
      status: status ?? this.status,
      appliedAt: appliedAt,
      statusUpdatedAt: statusUpdatedAt ?? this.statusUpdatedAt,
    );
  }
}

class AppNotificationItem {
  AppNotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.eventId,
    this.threadId,
  });

  final String id;
  final AppNotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  final String? eventId;
  final String? threadId;
}

class ReviewItem {
  ReviewItem({
    required this.id,
    required this.eventId,
    required this.author,
    required this.message,
    required this.rating,
    required this.createdAt,
  });

  final String id;
  final String eventId;
  final String author;
  final String message;
  final int rating;
  final DateTime createdAt;
}

class ParticipationItem {
  ParticipationItem({
    required this.id,
    required this.eventId,
    required this.volunteerId,
    required this.status,
    required this.confirmedHours,
  });

  final String id;
  final String eventId;
  final String volunteerId;
  final AttendanceStatus status;
  final int confirmedHours;
}

class ChatThreadItem {
  ChatThreadItem({
    required this.id,
    required this.volunteerId,
    required this.volunteerName,
    required this.organizerId,
    required this.organizerName,
    required this.eventId,
    required this.eventTitle,
    required this.updatedAt,
  });

  final String id;
  final String volunteerId;
  final String volunteerName;
  final String organizerId;
  final String organizerName;
  final String eventId;
  final String eventTitle;
  final DateTime updatedAt;
}

class ChatMessageItem {
  ChatMessageItem({
    required this.id,
    required this.threadId,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String threadId;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime createdAt;
}
