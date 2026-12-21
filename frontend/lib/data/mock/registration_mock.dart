/// The fixed text of pages 12 to 15. Everything that depends on a ticket or
/// an event comes from the server, through the helpers below.
abstract final class RegistrationMock {
  // Page 12 and 13: My events
  static const myEventsTitle = 'My events';
  static const tabs = ['Upcoming', 'Past'];

  /// The `when` value of `GET /registrations/mine` for each tab.
  static const tabValues = ['upcoming', 'past'];
  static const upcomingBannerTitle = 'You’re on the list.';
  static String upcomingBannerBody(String monthDay) =>
      'Your next campus moment is $monthDay.';
  static const viewTicket = 'View QR ticket';
  static const cancelRegistration = 'Cancel registration';
  static const confirmed = 'Confirmed';
  static const confirmedCaps = 'CONFIRMED';
  static const pastTitle = 'Good times, kept here.';
  static const pastBody = 'A look back at the moments you showed up for.';
  static const attended = 'Attended';
  static const missed = 'Missed';
  static const eventsAttended = 'Events attended';
  static const clubsExplored = 'Clubs explored';

  /// CONFIRMED  ·  DEC 17, 10:00 AM (two spaces on each side, as drawn).
  static String bigCardDate(String date) => '$confirmedCaps  ·  $date';

  /// The photos, in the order drawn. Events have no photo yet.
  static const upcomingCovers = ['innovation_summit.jpg', 'design_workshop.jpg'];
  static const pastCovers = ['design_workshop.jpg', 'innovation_summit.jpg'];

  // Page 14: ticket
  static const ticketTitle = 'Your event ticket';
  static const registered = 'You’re registered';
  static String studentId(String id) => 'Student ID $id';
  static const ticketNote =
      'Show this QR code at the entrance.\n'
      'This ticket can only be checked in once.';
  static const downloadTicket = 'Download ticket';
  static const viewEventDetails = 'View event details';

  // Page 15: cancel registration
  static const cancelTitle = 'Your registration';
  static const cantMakeIt = 'Can’t make it?';
  static String cancelQuestion(String title) =>
      'Cancel your registration for $title?';
  static const cancelBody =
      'Your spot will be released to another student and your QR ticket will '
      'no longer be valid.';
  static const keepTicket = 'Keep my ticket';
  static const confirmCancel = 'Yes, cancel registration';
  static const cancelFooter =
      'No cancellation fees. You can register again\n'
      'if places are still available.';

  /// "A · B", leaving out the parts that are missing.
  static String joined(List<String?> parts) =>
      parts.where((p) => p != null && p.isNotEmpty).join(' · ');
}
