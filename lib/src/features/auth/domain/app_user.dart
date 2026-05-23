class AppUser {
  final String id;
  final String email;
  final String name;
  final DateTime createdAt;
  final DateTime? lastLogin;
  final Map<String, dynamic> preferences;
  final int totalHabitsCreated;
  final int totalDaysTracked;

  AppUser({
    required this.id,
    required this.email,
    required this.name,
    required this.createdAt,
    this.lastLogin,
    Map<String, dynamic>? preferences,
    this.totalHabitsCreated = 0,
    this.totalDaysTracked = 0,
  }) : preferences = preferences ??
            {
              'theme': 'light',
              'notifications': true,
              'reminders': true,
              'language': 'en',
            };

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
      'lastLogin': lastLogin?.toIso8601String(),
      'preferences': preferences,
      'totalHabitsCreated': totalHabitsCreated,
      'totalDaysTracked': totalDaysTracked,
    };
  }

  factory AppUser.fromFirestore(Map<String, dynamic> data, String id) {
    return AppUser(
      id: id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      createdAt: DateTime.parse(data['createdAt']),
      lastLogin:
          data['lastLogin'] != null ? DateTime.parse(data['lastLogin']) : null,
      preferences: Map<String, dynamic>.from(data['preferences'] ?? {}),
      totalHabitsCreated: data['totalHabitsCreated'] ?? 0,
      totalDaysTracked: data['totalDaysTracked'] ?? 0,
    );
  }

  AppUser copyWith({
    String? email,
    String? name,
    DateTime? lastLogin,
    Map<String, dynamic>? preferences,
    int? totalHabitsCreated,
    int? totalDaysTracked,
  }) {
    return AppUser(
      id: id,
      email: email ?? this.email,
      name: name ?? this.name,
      createdAt: createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      preferences: preferences ?? this.preferences,
      totalHabitsCreated: totalHabitsCreated ?? this.totalHabitsCreated,
      totalDaysTracked: totalDaysTracked ?? this.totalDaysTracked,
    );
  }

  bool get isDarkMode => preferences['theme'] == 'dark';
  bool get notificationsEnabled => preferences['notifications'] == true;
  bool get remindersEnabled => preferences['reminders'] == true;
  String get language => preferences['language'] ?? 'en';
}
