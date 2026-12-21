/// The `user` object from log in and sign-up (Docs/API.md, section 3).
class AppUser {
  const AppUser({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.role,
    this.studentId,
    required this.universityId,
    this.clubId,
    this.clubStatus,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    userId: json['user_id'] as int,
    fullName: json['full_name'] as String,
    email: json['email'] as String,
    role: json['role'] as String,
    studentId: json['student_id'] as String?,
    universityId: json['university_id'] as int,
    clubId: json['club_id'] as int?,
    clubStatus: json['club_status'] as String?,
  );

  final int userId;
  final String fullName;
  final String email;

  /// `student` or `club_representative`.
  final String role;
  final String? studentId;
  final int universityId;
  final int? clubId;

  /// `pending`, `approved` or `rejected`, for representatives only.
  final String? clubStatus;

  bool get isClubRepresentative => role == 'club_representative';

  AppUser copyWith({String? fullName, String? studentId}) => AppUser(
    userId: userId,
    fullName: fullName ?? this.fullName,
    email: email,
    role: role,
    studentId: studentId ?? this.studentId,
    universityId: universityId,
    clubId: clubId,
    clubStatus: clubStatus,
  );

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'full_name': fullName,
    'email': email,
    'role': role,
    'student_id': studentId,
    'university_id': universityId,
    'club_id': clubId,
    'club_status': clubStatus,
  };
}

/// `GET /profile`.
class Profile {
  const Profile({
    required this.fullName,
    required this.email,
    required this.role,
    this.studentId,
    required this.universityName,
    required this.attendedCount,
    required this.upcomingCount,
    required this.followingCount,
    required this.savedCount,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
    fullName: json['full_name'] as String,
    email: json['email'] as String,
    role: json['role'] as String,
    studentId: json['student_id'] as String?,
    universityName: json['university_name'] as String,
    attendedCount: json['attended_count'] as int,
    upcomingCount: json['upcoming_count'] as int,
    followingCount: json['following_count'] as int,
    savedCount: json['saved_count'] as int,
  );

  final String fullName;
  final String email;
  final String role;
  final String? studentId;
  final String universityName;
  final int attendedCount;
  final int upcomingCount;
  final int followingCount;
  final int savedCount;
}

/// `GET /profile/preferences`.
class Preferences {
  const Preferences({
    required this.eventReminders,
    required this.eventUpdates,
    required this.clubUpdates,
  });

  factory Preferences.fromJson(Map<String, dynamic> json) => Preferences(
    eventReminders: json['event_reminders'] as bool,
    eventUpdates: json['event_updates'] as bool,
    clubUpdates: json['club_updates'] as bool,
  );

  final bool eventReminders;
  final bool eventUpdates;
  final bool clubUpdates;
}

/// One row of `GET /universities`.
class University {
  const University(this.id, this.name);

  factory University.fromJson(Map<String, dynamic> json) =>
      University(json['university_id'] as int, json['name'] as String);

  final int id;
  final String name;
}
