class DashboardMock {
  // Page 20: club dashboard. The numbers come from
  // GET /clubs/<club_id>/dashboard, the club name from GET /clubs/<club_id>.
  static const workspaceLabel = 'CLUB WORKSPACE';

  /// The period row's text, and the `period` value it sends. Tapping the row
  /// switches between the two.
  static const periods = ['This semester', 'This month'];
  static const periodValues = ['semester', 'month'];
  static const registrationsLabel = 'Registrations';
  static const attendanceRateLabel = 'Attendance rate';
  static const eventsHostedLabel = 'Events hosted';
  static const followersLabel = 'Club followers';
  static const weekTitle = 'Your week at a glance';
  static const weekDays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  /// The tallest bar, in pixels.
  static const weekBarMax = 86.0;
  static const nextTitle = 'Happening next';
  static const manage = 'Manage';
  static const openScanner = 'Open QR scanner';

  /// 1,248
  static String count(int n) =>
      n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');

  static String _arrow(int n) => n < 0 ? '↓' : '↑';

  /// ↑ 18% this semester. '' when there is nothing to compare with.
  static String registrationsChange(int? percent, int periodIndex) =>
      percent == null
      ? ''
      : '${_arrow(percent)} ${percent.abs()}% '
            '${periods[periodIndex].toLowerCase()}';

  /// 84%
  static String wholePercent(double rate) => '${rate.round()}%';

  /// ↑ 6 points. '' when there is nothing to compare with.
  static String attendanceChange(int? points) => points == null
      ? ''
      : '${_arrow(points)} ${points.abs()} '
            '${points.abs() == 1 ? 'point' : 'points'}';

  /// +18%, beside the week chart. '' when there is nothing to compare with.
  static String weekChange(int? percent) =>
      percent == null ? '' : '${percent < 0 ? '−' : '+'}${percent.abs()}%';

  /// DEC 17 · 248 / 300 registered
  static String nextEventInfo(String day, int registered, int? capacity) =>
      '$day · ${capacity == null ? '$registered' : '$registered / $capacity'}'
      ' registered';

  // Pages 26 to 31: check-in. Student, ticket and event details come from
  // POST /check-in, the numbers from GET /events/<id>/attendance and
  // GET /events/<id>/students.

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String _day(DateTime d) => '${_months[d.month - 1]} ${d.day}';

  /// Dec 17 · Main Auditorium
  static String eventPlace(DateTime date, String? location) =>
      [_day(date), ?location].join(' · ');
  static String studentIdLine(String id) => 'Student ID $id';
  static String ticketLine(String code) => 'Ticket $code';

  static String _clock(DateTime d) {
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final period = d.hour < 12 ? 'AM' : 'PM';
    return '$hour:${d.minute.toString().padLeft(2, '0')} $period';
  }

  // Page 26: scanner
  static const scanTitle = 'Scan attendance';
  static const scanHint = 'Position the ticket inside the frame';
  static const cameraPreview = 'Camera preview';

  /// The code drawn in the preview picture (there is no camera yet).
  static const previewQr = 'TKT-2026-0842';
  static const scanTips =
      'Tickets are validated automatically.\nKeep the QR code steady and well lit.';
  static String checkedInCount(int n) => '$n checked in';
  static String registeredCount(int n) => '$n registered';
  static const enterManually = 'Enter ticket ID manually';
  static const flashlight = 'Flashlight off  ·  Tap to turn on';

  // "Enter ticket ID manually": not designed, so a plain dialog.
  static const manualTitle = 'Enter ticket ID';
  static const manualLabel = 'Ticket ID';
  static const manualHint = 'e.g. TKT-2026-A8F3K2';
  static const manualCheckIn = 'Check in';
  static const manualCancel = 'Cancel';

  // Pages 27-29: check-in results
  static const resultTitle = 'Check-in result';
  static const successHeading = 'You’re checked in!';
  static const successSub = 'Welcome in. Make it a great one.';

  /// Checked in Dec 17 at 9:41 AM
  static String successTime(DateTime d) =>
      'Checked in ${_day(d)} at ${_clock(d)}';
  static const scanNext = 'Scan next ticket';
  static const viewList = 'View attendance list';
  static const savedTitle = 'Attendance saved';
  static const savedBody =
      'This student is now included in your attendance report.';

  static const invalidHeading = 'Invalid ticket';
  static const invalidSub = 'This QR code isn’t valid for this event.';
  static const invalidHint = 'Ask the student to open the correct ticket.';
  static const tryAnother = 'Try another ticket';
  static const findManually = 'Find student manually';
  static const helpTitle = 'Need a hand?';
  static const helpBody =
      'Verify the student’s registration in the student list before allowing entry.';

  static const usedHeading = 'Already checked in';
  static const usedSub =
      'This ticket has already been used.\nNo second check-in was recorded.';

  /// First check-in: Dec 17 at 9:38 AM
  static String usedFirst(DateTime d) =>
      'First check-in: ${_day(d)} at ${_clock(d)}';
  static const onceTitle = 'One ticket. One check-in.';
  static const onceBody =
      'For your event’s security, a QR ticket can only be used once.';

  // Page 30: attendance report. The numbers come from
  // GET /events/<event_id>/attendance.
  static const reportTitle = 'Attendance report';
  static const registeredLabel = 'Registered';
  static const attendedLabel = 'Attended';
  static const absentLabel = 'Absent';
  static const roomTitle = 'A room full of possibilities';
  static const exportReport = 'Export attendance report';

  /// 79.8%
  static String exactPercent(double rate) => '${rate.toStringAsFixed(1)}%';

  /// 198 of 248 registered students checked in
  static String roomSub(int attended, int registered) =>
      '$attended of $registered registered students checked in';
  static String legendAttended(int n) => '● Attended  $n';
  static String legendAbsent(int n) => '○ Absent  $n';

  /// A strong turnout. The design only has this one; the other two are ours.
  static String turnoutTitle(double rate) => rate >= 75
      ? 'A strong turnout.'
      : rate >= 50
      ? 'A good turnout.'
      : 'A quieter turnout.';

  /// Almost 4 in 5 registered students attended. Most check-ins happened
  /// before 10:15 AM.
  static String turnoutBody(double rate, String? mostBy) {
    final first = rate >= 100
        ? 'Every registered student attended.'
        : rate <= 0
        ? 'No registered students checked in yet.'
        : '${_share(rate)} registered students attended.';
    return mostBy == null
        ? first
        : '$first Most check-ins happened before $mostBy.';
  }

  /// "Almost 4 in 5": the closest simple share, and whether it is a little
  /// under or over.
  static String _share(double rate) {
    const shares = [
      (1, 10),
      (1, 5),
      (1, 4),
      (1, 3),
      (2, 5),
      (1, 2),
      (3, 5),
      (2, 3),
      (3, 4),
      (4, 5),
      (9, 10),
    ];
    var best = shares.first;
    for (final share in shares) {
      if ((share.$1 * 100 / share.$2 - rate).abs() <
          (best.$1 * 100 / best.$2 - rate).abs()) {
        best = share;
      }
    }
    final diff = rate - best.$1 * 100 / best.$2;
    final word = diff < -0.05
        ? 'Almost'
        : diff > 0.05
        ? 'Over'
        : 'Exactly';
    return '$word ${best.$1} in ${best.$2}';
  }

  // Page 31: registered students
  static const studentsTitle = 'Registered students';
  static const export = 'Export';
  static const searchHint = 'Search name or student ID';
  static const studentListTitle = 'Student list';
  static const chips = ['All students', 'Checked in', 'Absent'];

  /// The `status` value of each chip.
  static const chipStatuses = ['all', 'checked_in', 'absent'];
  static const checkedInLabel = 'Checked in';

  /// Showing 5 of 248
  static String showing(int shown, int total) => 'Showing $shown of $total';
  static const loadMore = 'Load more students';
  static String idLine(String? id) => id == null ? '' : 'ID $id';
}
