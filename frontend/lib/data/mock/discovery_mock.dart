// The fixed text of the Event Discovery screens. Events, categories, clubs
// and names come from the server; the helpers below turn them into text.

abstract final class DiscoveryMock {
  /// Hey Alex, find your next.
  static String greeting(String fullName) {
    final first = fullName.trim().split(RegExp(r'\s+')).first;
    return first.isEmpty ? 'Find your next.' : 'Hey $first, find your next.';
  }

  static const searchHint = 'Search events, clubs, and more';

  /// The first chip on Discover. The others are the categories.
  static const forYou = 'For you';

  static const searchCategories = ['All events', 'This month', 'Free'];

  static const spotlightTitle = 'The campus spotlight';
  static const comingUpTitle = 'Coming up for you';
  static const seeAll = 'See all';
  static const viewAll = 'View all';

  /// How many events Discover shows: one spotlight, the rest coming up.
  static const discoverCount = 4;

  /// The photos, in the order drawn. Events have no photo yet.
  static const covers = ['innovation_summit.jpg', 'design_workshop.jpg'];

  static String price(bool isFree) => isFree ? 'Free' : 'Paid';

  /// Main Auditorium  ·  Free entry (two spaces each side, as drawn).
  static String spotlightSubtitle(String? location, bool isFree) =>
      [?location, isFree ? 'Free entry' : 'Paid entry'].join('  ·  ');

  /// Innovation Society · Free
  static String tileSubtitle(String clubName, bool isFree) =>
      '$clubName · ${price(isFree)}';

  static const searchResultsTitle = 'Find your next event';

  // Saved events: not designed, so page 9's layout without search.
  static const savedTitle = 'Saved events';
  static const savedHeading = 'Your saved events';
  static const savedEmptyTitle = 'Nothing saved yet.';
  static const savedEmptyBody = 'Tap the heart on an event to keep it here.';

  /// Results for “Innovation”, or Upcoming events with no search.
  static String resultsHeading(String search) => search.trim().isEmpty
      ? 'Upcoming events'
      : 'Results for “${search.trim()}”';

  /// 3 events
  static String eventCount(int n) => n == 1 ? '1 event' : '$n events';

  static const curiosityBannerTitle = 'A little curiosity goes a long way.';
  static const curiosityBannerBody =
      'Try a club, a topic, or something entirely new.';

  static const filterTitle = 'Filter events';
  static const reset = 'Reset';
  static const filterHeading = 'A little more you.';
  static const filterDescription =
      'Find what fits your interests and schedule.';
  static const categoryLabel = 'Category';
  static const whenLabel = 'When';
  static const organizedBy = 'Organized by';

  /// The first category chip. The others come from `GET /categories`.
  static const allCategories = 'All categories';
  static const filterTimes = ['Any time', 'Today', 'This week'];

  /// The date row when no dates are chosen.
  static const anyDate = 'Any date';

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

  /// Dec, for the date row (Dec 14 – Dec 20, 2026).
  static String monthShort(int month) => _months[month - 1];

  /// The first club. The others come from `GET /clubs`.
  static const allClubs = 'All clubs';

  /// Show 8 events
  static String showEvents(int n) => n == 1 ? 'Show 1 event' : 'Show $n events';

  static const eventDetailsTitle = 'Event details';
  static const freeEntry = 'Free entry';
  static const paidEntry = 'Paid entry';

  /// The heading above the description. The design's heading was written for
  /// one event, so events show this instead.
  static const aboutHeading = 'About this event';

  /// 248 going · 52 spots left
  static String attendance(int registered, int? spotsLeft) {
    final going = '$registered going';
    if (spotsLeft == null) return going;
    return spotsLeft == 1
        ? '$going · 1 spot left'
        : '$going · $spotsLeft spots left';
  }

  static String registerLabel(bool isFree) =>
      isFree ? 'Register for free' : 'Register';
  static const viewTicket = 'View my ticket';
  static const ticketFooter = 'One ticket per student · Cancel anytime';
}
