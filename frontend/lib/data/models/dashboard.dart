import 'event.dart';

/// The answer of `GET /clubs/<club_id>/dashboard` (endpoint 34).
class Dashboard {
  const Dashboard({
    required this.registrations,
    this.registrationsChangePercent,
    required this.attendanceRate,
    this.attendanceChangePoints,
    required this.eventsHosted,
    required this.followers,
    required this.weekRegistrations,
    this.nextEvent,
  });

  factory Dashboard.fromJson(Map<String, dynamic> json) => Dashboard(
    registrations: json['registrations'] as int,
    registrationsChangePercent: (json['registrations_change_percent'] as num?)
        ?.round(),
    attendanceRate: (json['attendance_rate'] as num).toDouble(),
    attendanceChangePoints: (json['attendance_change_points'] as num?)?.round(),
    eventsHosted: json['events_hosted'] as int,
    followers: json['followers'] as int,
    weekRegistrations: [
      for (final n in json['week_registrations'] as List) (n as num).toInt(),
    ],
    nextEvent: json['next_event'] == null
        ? null
        : Event.fromJson(json['next_event'] as Map<String, dynamic>),
  );

  final int registrations;

  /// Compared with the previous period. null: nothing to compare with.
  final int? registrationsChangePercent;
  final double attendanceRate;
  final int? attendanceChangePoints;
  final int eventsHosted;
  final int followers;

  /// Seven numbers, Monday to Sunday of the current week.
  final List<int> weekRegistrations;

  /// The club's next published event.
  final Event? nextEvent;
}

/// The answer of `GET /events/<event_id>/attendance` (endpoint 32).
class Attendance {
  const Attendance({
    required this.registered,
    required this.attended,
    required this.absent,
    required this.attendanceRate,
    this.mostCheckedInBy,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) => Attendance(
    registered: json['registered'] as int,
    attended: json['attended'] as int,
    absent: json['absent'] as int,
    attendanceRate: (json['attendance_rate'] as num).toDouble(),
    mostCheckedInBy: json['most_checked_in_by'] == null
        ? null
        : DateTime.parse(json['most_checked_in_by'] as String),
  );

  final int registered;
  final int attended;
  final int absent;

  /// A percentage with 1 decimal.
  final double attendanceRate;

  /// More than half of the check-ins happened before this time.
  final DateTime? mostCheckedInBy;
}
