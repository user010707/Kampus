// Static mock content for the Event Discovery screens.
// Keep all discovery screen text and event data here.

abstract final class DiscoveryMock {
  static const universityName = 'NORTHBRIDGE UNIVERSITY';
  static const greeting = 'Hey Alex, find your next.';
  static const searchHint = 'Search events, clubs, and more';

  static const discoverCategories = [
    'For you',
    'Tech',
    'Arts',
    'Social',
  ];

  static const searchCategories = [
    'All events',
    'This month',
    'Free',
  ];

  static const spotlightTitle = 'The campus spotlight';
  static const comingUpTitle = 'Coming up for you';

  static const summit = {
    'image': 'innovation_summit.jpg',
    'date': 'THU, DEC 17 · 10:00 AM',
    'shortDate': 'DEC 17 · 10:00 AM',
    'title': 'Campus Innovation Summit',
    'subtitle': 'Main Auditorium  ·  Free entry',
    'club': 'Innovation Society',
  };

  static const designJam = {
    'image': 'design_workshop.jpg',
    'date': 'SAT, DEC 19 · 2:00 PM',
    'shortDate': 'DEC 19 · 2:00 PM',
    'title': 'Design Jam ’26',
    'subtitle': 'Innovation Society · Free',
    'club': 'Innovation Society',
  };

  static const foundersCoffee = {
    'image': 'innovation_summit.jpg',
    'date': 'DEC 22 · 11:00 AM',
    'title': 'Founders & Coffee',
    'subtitle': 'Entrepreneurship Club · Free',
    'club': 'Entrepreneurship Club',
  };

  static const searchResultsTitle = 'Find your next event';
  static const searchInitialValue = 'Innovation';
  static const resultsHeading = 'Results for “Innovation”';
  static const resultsCount = '3 events';

  static const searchResults = [
    summit,
    designJam,
    foundersCoffee,
  ];

  static const curiosityBannerTitle =
      'A little curiosity goes a long way.';
  static const curiosityBannerBody =
      'Try a club, a topic, or something entirely new.';

  static const filterTitle = 'Filter events';
  static const filterHeading = 'A little more you.';
  static const filterDescription =
      'Find what fits your interests and schedule.';

  static const filterCategories = [
    'All categories',
    'Technology',
    'Arts',
    'Social',
    'Sports',
    'Career',
  ];

  static const filterTimes = [
    'Any time',
    'Today',
    'This week',
  ];

  static const dateRange = 'Dec 14 – Dec 20, 2026';

  static const clubs = [
    'All clubs',
    'Innovation Society',
    'Design Collective',
  ];

  static const showEventsLabel = 'Show 8 events';

  static const eventDetailsTitle = 'Event details';
  static const eventTags = ['Technology', 'Free entry'];
  static const eventTitleLine1 = 'Campus Innovation';
  static const eventTitleLine2 = 'Summit';
  static const eventDateTime = 'Thu, Dec 17 · 10:00 AM – 4:00 PM';
  static const eventLocation =
      'Main Auditorium, Northbridge University';
  static const eventDescriptionHeading =
      'Ideas that start something.';
  static const eventDescription =
      'Meet student founders, explore bold ideas, and\n'
      'connect with the people building what’s next. Talks,\n'
      'demos, and conversations worth having.';
  static const eventClub = 'Innovation Society';
  static const eventAttendance = '248 going · 52 spots left';
  static const registerLabel = 'Register for free';
  static const ticketFooter =
      'One ticket per student · Cancel anytime';
}
