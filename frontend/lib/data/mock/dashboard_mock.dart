class MockStudent {
  final String name;
  final String id;
  final bool checkedIn;
  const MockStudent(this.name, this.id, this.checkedIn);
}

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

  // Shared event / ticket
  static const eventName = 'Campus Innovation Summit';
  static const eventPlace = 'Dec 17 · Main Auditorium';
  static const ticketCode = 'TKT-2026-0842';
  static const studentName = 'Alex Morgan';
  static const studentIdLine = 'Student ID 202601248';
  static const ticketLine = 'Ticket TKT-2026-0842';

  // Page 26: scanner
  static const scanTitle = 'Scan attendance';
  static const scanHint = 'Position the ticket inside the frame';
  static const cameraPreview = 'Camera preview';
  static const scanTips =
      'Tickets are validated automatically.\nKeep the QR code steady and well lit.';
  static const checkedInCount = '198 checked in';
  static const registeredCount = '248 registered';
  static const enterManually = 'Enter ticket ID manually';
  static const flashlight = 'Flashlight off  ·  Tap to turn on';

  // Pages 27-29: check-in results
  static const resultTitle = 'Check-in result';
  static const successHeading = 'You’re checked in!';
  static const successSub = 'Welcome in. Make it a great one.';
  static const successTime = 'Checked in Dec 17 at 9:41 AM';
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
  static const usedFirst = 'First check-in: Dec 17 at 9:38 AM';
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
  static const showing = 'Showing 5 of 248';
  static const loadMore = 'Load more students';
  static const students = <MockStudent>[
    MockStudent('Alex Morgan', '202601248', true),
    MockStudent('Jamie Chen', '202601067', true),
    MockStudent('Taylor Brooks', '202601103', false),
    MockStudent('Sam Rivera', '202601212', true),
    MockStudent('Jordan Lee', '202601309', false),
  ];
}
