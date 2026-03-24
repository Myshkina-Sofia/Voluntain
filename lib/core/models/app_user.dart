import 'app_role.dart';

class AppUser {
  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.skills,
    this.helpCategories = const <String>[],
    required this.confirmedHours,
    required this.rating,
  });

  final String id;
  final String name;
  final String email;
  final AppRole role;
  final List<String> skills;
  final List<String> helpCategories;
  final int confirmedHours;
  final double rating;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final dynamic rawSkills = json['skills'];
    final List<String> skills = switch (rawSkills) {
      List<dynamic>() => rawSkills.map((item) => item.toString()).toList(),
      _ => const <String>[],
    };
    final dynamic rawHelpCategories =
        json['helpCategories'] ?? json['help_categories'];
    final List<String> helpCategories = switch (rawHelpCategories) {
      List<dynamic>() =>
        rawHelpCategories
            .map((item) => item.toString())
            .where((item) => item.trim().isNotEmpty)
            .toList(),
      _ => const <String>[],
    };

    return AppUser(
      id: json['id'].toString(),
      name: json['name'].toString(),
      email: json['email'].toString(),
      role: parseAppRole(json['role'].toString()),
      skills: skills,
      helpCategories: helpCategories,
      confirmedHours: (json['confirmedHours'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
    );
  }

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    AppRole? role,
    List<String>? skills,
    List<String>? helpCategories,
    int? confirmedHours,
    double? rating,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      skills: skills ?? this.skills,
      helpCategories: helpCategories ?? this.helpCategories,
      confirmedHours: confirmedHours ?? this.confirmedHours,
      rating: rating ?? this.rating,
    );
  }
}
