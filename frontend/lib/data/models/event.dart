/// The `event` object (Docs/API.md, section 6).
class Event {
  const Event({
    required this.eventId,
    required this.clubId,
    required this.clubName,
    this.categoryId,
    this.category,
    required this.title,
    this.description,
    required this.eventDate,
    this.endDate,
    this.location,
    this.capacity,
    required this.registeredCount,
    this.spotsLeft,
    required this.price,
    required this.isFree,
    required this.status,
    required this.isSaved,
    required this.isRegistered,
    this.registrationId,
  });

  factory Event.fromJson(Map<String, dynamic> json) => Event(
    eventId: json['event_id'] as int,
    clubId: json['club_id'] as int,
    clubName: json['club_name'] as String,
    categoryId: json['category_id'] as int?,
    category: json['category'] as String?,
    title: json['title'] as String,
    description: json['description'] as String?,
    eventDate: DateTime.parse(json['event_date'] as String),
    endDate: json['end_date'] == null
        ? null
        : DateTime.parse(json['end_date'] as String),
    location: json['location'] as String?,
    capacity: json['capacity'] as int?,
    registeredCount: json['registered_count'] as int,
    spotsLeft: json['spots_left'] as int?,
    price: (json['price'] as num).toDouble(),
    isFree: json['is_free'] as bool,
    status: json['status'] as String,
    isSaved: json['is_saved'] as bool,
    isRegistered: json['is_registered'] as bool,
    registrationId: json['registration_id'] as int?,
  );

  final int eventId;
  final int clubId;
  final String clubName;
  final int? categoryId;
  final String? category;
  final String title;
  final String? description;
  final DateTime eventDate;
  final DateTime? endDate;
  final String? location;

  /// null when there is no limit.
  final int? capacity;
  final int registeredCount;
  final int? spotsLeft;
  final double price;
  final bool isFree;

  /// `draft`, `published`, `cancelled` or `completed`.
  final String status;
  final bool isSaved;
  final bool isRegistered;
  final int? registrationId;

  bool get isDraft => status == 'draft';
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// Dec 17, 2026
String formatEventDay(DateTime date) =>
    '${_months[date.month - 1]} ${date.day}, ${date.year}';

/// 10 AM, or 10:30 AM when the minutes are not zero.
String formatEventHour(int hour, int minute) {
  final shown = hour % 12 == 0 ? 12 : hour % 12;
  final period = hour < 12 ? 'AM' : 'PM';
  if (minute == 0) return '$shown $period';
  return '$shown:${minute.toString().padLeft(2, '0')} $period';
}

/// DEC 17 · 10:00 AM, as on the event cards.
String formatEventCardDate(DateTime date) {
  final shown = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final period = date.hour < 12 ? 'AM' : 'PM';
  final minute = date.minute.toString().padLeft(2, '0');
  return '${_months[date.month - 1].toUpperCase()} ${date.day} · '
      '$shown:$minute $period';
}

/// 2026-12-17T10:00:00, the date format the backend reads.
String toApiDate(DateTime date) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)}'
      'T${two(date.hour)}:${two(date.minute)}:00';
}

const _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

const _dayNames = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
];

/// 10:00 AM
String formatClockTime(DateTime date) {
  final shown = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final period = date.hour < 12 ? 'AM' : 'PM';
  return '$shown:${date.minute.toString().padLeft(2, '0')} $period';
}

/// December 17
String formatMonthDay(DateTime date) =>
    '${_monthNames[date.month - 1]} ${date.day}';

/// Thursday, December 17
String formatLongDay(DateTime date) =>
    '${_dayNames[date.weekday - 1]}, ${formatMonthDay(date)}';

/// DEC 17, 10:00 AM, as on the big My events card.
String formatShortDateTime(DateTime date) =>
    '${_months[date.month - 1].toUpperCase()} ${date.day}, '
    '${formatClockTime(date)}';

/// THU, DEC 17 · 10:00 AM, as on the ticket.
String formatTicketDate(DateTime date) =>
    '${_dayNames[date.weekday - 1].substring(0, 3).toUpperCase()}, '
    '${_months[date.month - 1].toUpperCase()} ${date.day} · '
    '${formatClockTime(date)}';

/// Thu, Dec 17 · 10:00 AM – 4:00 PM. The end shows its day too when the
/// event ends on another day.
String formatEventSpan(DateTime start, DateTime? end) {
  final day = formatLongDay(start).split(', ');
  final first = '${day[0].substring(0, 3)}, '
      '${_months[start.month - 1]} ${start.day} · ${formatClockTime(start)}';
  if (end == null) return first;
  final sameDay = end.year == start.year &&
      end.month == start.month &&
      end.day == start.day;
  return sameDay
      ? '$first – ${formatClockTime(end)}'
      : '$first – ${_months[end.month - 1]} ${end.day}, ${formatClockTime(end)}';
}
