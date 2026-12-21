class MockStudent {
  final String name;
  final String id;
  final bool checkedIn;
  const MockStudent(this.name, this.id, this.checkedIn);
}

class DashboardMock {
  // Page 20: club dashboard
  static const workspaceLabel = 'CLUB WORKSPACE';
  static const clubName = 'Innovation Society';
  static const period = 'This semester';
  static const registrations = '1,248';
  static const registrationsChange = '↑ 18% this semester';
  static const attendanceRate = '84%';
  static const attendanceChange = '↑ 6 points';
  static const eventsHosted = '12';
  static const followers = '642';
  static const weekTitle = 'Your week at a glance';
  static const weekChange = '+18%';
  static const weekDays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const weekBarHeights = <double>[26, 42, 34, 68, 55, 86, 60];
  static const weekHighlight = 5;
  static const nextTitle = 'Happening next';
  static const manage = 'Manage';
  static const nextEventName = 'Campus Innovation Summit';
  static const nextEventInfo = 'DEC 17 · 248 / 300 registered';
  static const openScanner = 'Open QR scanner';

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

  // Page 30: attendance report
  static const reportTitle = 'Attendance report';
  static const reportEventInfo = 'Dec 17, 2026 · Main Auditorium';
  static const registered = '248';
  static const attended = '198';
  static const absent = '50';
  static const attendanceRateExact = '79.8%';
  static const roomTitle = 'A room full of possibilities';
  static const roomSub = '198 of 248 registered students checked in';
  static const legendAttended = '● Attended  198';
  static const legendAbsent = '○ Absent  50';
  static const turnoutTitle = 'A strong turnout.';
  static const turnoutBody =
      'Almost 4 in 5 registered students attended. Most check-ins happened before 10:15 AM.';
  static const exportReport = 'Export attendance report';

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
