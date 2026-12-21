import 'event.dart';

/// One row of My events (endpoint 28).
class MyEventItem {
  const MyEventItem({
    required this.registrationId,
    required this.ticketCode,
    required this.status,
    required this.attended,
    required this.event,
  });

  factory MyEventItem.fromJson(Map<String, dynamic> json) => MyEventItem(
    registrationId: json['registration_id'] as int,
    ticketCode: json['ticket_code'] as String,
    status: json['status'] as String,
    attended: json['attended'] as bool,
    event: Event.fromJson(json['event'] as Map<String, dynamic>),
  );

  final int registrationId;
  final String ticketCode;

  /// `confirmed`. Cancelled registrations are not listed.
  final String status;

  /// Checked in. In the Past tab, false is shown as "Missed".
  final bool attended;
  final Event event;
}

/// The answer of endpoint 28: one tab of My events and the two numbers.
class MyEvents {
  const MyEvents({
    required this.eventsAttended,
    required this.clubsExplored,
    required this.items,
  });

  factory MyEvents.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] as Map<String, dynamic>;
    return MyEvents(
      eventsAttended: stats['events_attended'] as int,
      clubsExplored: stats['clubs_explored'] as int,
      items: [
        for (final item in json['items'] as List)
          MyEventItem.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  final int eventsAttended;
  final int clubsExplored;
  final List<MyEventItem> items;
}

/// One ticket, for the QR screen (endpoint 29).
class Ticket {
  const Ticket({
    required this.registrationId,
    required this.ticketCode,
    required this.qrData,
    required this.status,
    required this.checkedIn,
    required this.studentName,
    this.studentId,
    this.university,
    required this.event,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    final student = json['student'] as Map<String, dynamic>;
    return Ticket(
      registrationId: json['registration_id'] as int,
      ticketCode: json['ticket_code'] as String,
      qrData: json['qr_data'] as String,
      status: json['status'] as String,
      checkedIn: json['checked_in'] as bool,
      studentName: student['full_name'] as String,
      studentId: student['student_id'] as String?,
      university: json['university'] as String?,
      event: Event.fromJson(json['event'] as Map<String, dynamic>),
    );
  }

  final int registrationId;
  final String ticketCode;

  /// The text drawn as the QR code. The scanner sends it to `POST /check-in`.
  final String qrData;
  final String status;
  final bool checkedIn;
  final String studentName;
  final String? studentId;

  /// The university of the club running the event.
  final String? university;
  final Event event;
}
