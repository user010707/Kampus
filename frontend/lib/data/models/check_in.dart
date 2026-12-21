import 'event.dart';

/// The answer of `POST /check-in` (endpoint 31). [result] is `checked_in`,
/// `already_checked_in` or `invalid`; the student fields are null for
/// `invalid`.
class CheckInResult {
  const CheckInResult({
    required this.result,
    required this.message,
    this.studentName,
    this.studentId,
    this.ticketCode,
    this.time,
    this.checkedInCount,
    this.registeredCount,
  });

  factory CheckInResult.fromJson(Map<String, dynamic> json) {
    final student = json['student'] as Map<String, dynamic>?;
    final time = json['check_in_time'] ?? json['first_check_in_time'];
    return CheckInResult(
      result: json['result'] as String,
      message: json['message'] as String,
      studentName: student?['full_name'] as String?,
      studentId: student?['student_id'] as String?,
      ticketCode: json['ticket_code'] as String?,
      time: time == null ? null : DateTime.parse(time as String),
      checkedInCount: json['checked_in_count'] as int?,
      registeredCount: json['registered_count'] as int?,
    );
  }

  final String result;
  final String message;
  final String? studentName;
  final String? studentId;
  final String? ticketCode;

  /// When this check-in happened, or for an already used ticket, when the
  /// first one did.
  final DateTime? time;
  final int? checkedInCount;
  final int? registeredCount;
}

/// What the three result pages are opened with.
class CheckInOutcome {
  const CheckInOutcome(this.event, this.result);

  final Event event;
  final CheckInResult result;
}

/// One row of Registered students (endpoint 33).
class RegisteredStudent {
  const RegisteredStudent({
    required this.userId,
    required this.fullName,
    this.studentId,
    required this.ticketCode,
    required this.checkedIn,
  });

  factory RegisteredStudent.fromJson(Map<String, dynamic> json) =>
      RegisteredStudent(
        userId: json['user_id'] as int,
        fullName: json['full_name'] as String,
        studentId: json['student_id'] as String?,
        ticketCode: json['ticket_code'] as String,
        checkedIn: json['status'] == 'checked_in',
      );

  final int userId;
  final String fullName;
  final String? studentId;

  /// Lets "Find student manually" check this student in.
  final String ticketCode;
  final bool checkedIn;
}

/// One page of `GET /events/<event_id>/students`.
class StudentPage {
  const StudentPage({
    required this.registered,
    required this.checkedIn,
    required this.absent,
    required this.hasMore,
    required this.items,
  });

  factory StudentPage.fromJson(Map<String, dynamic> json) => StudentPage(
    registered: json['registered'] as int,
    checkedIn: json['checked_in'] as int,
    absent: json['absent'] as int,
    hasMore: json['has_more'] as bool,
    items: [
      for (final row in json['items'] as List)
        RegisteredStudent.fromJson(row as Map<String, dynamic>),
    ],
  );

  final int registered;
  final int checkedIn;
  final int absent;
  final bool hasMore;
  final List<RegisteredStudent> items;
}
