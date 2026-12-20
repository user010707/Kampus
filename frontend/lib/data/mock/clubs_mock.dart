// Text and numbers shown on the club screens.
// Replace with API data later.

/// One row in the Clubs list.
class ClubRowMock {
  const ClubRowMock({
    required this.icon,
    required this.iconWidth,
    required this.iconHeight,
    required this.name,
    required this.details,
  });

  final String icon;
  final double iconWidth;
  final double iconHeight;
  final String name;
  final String details;
}

abstract final class ClubsMock {
  // Clubs (page 16)
  static const clubsTitle = 'Find your people';
  static const clubsHeading = 'Big interests.\nYour kind of community.';
  static const searchHint = 'Search clubs';
  static const chips = ['All clubs', 'Tech', 'Creative', 'Social'];
  static const listTitle = 'Clubs on campus';
  static const listCount = '24 clubs';
  static const clubs = [
    ClubRowMock(
      icon: 'code',
      iconWidth: 24,
      iconHeight: 20,
      name: 'Innovation Society',
      details: 'Technology · 642 members',
    ),
    ClubRowMock(
      icon: 'pencil',
      iconWidth: 19,
      iconHeight: 20,
      name: 'Design Collective',
      details: 'Arts & design · 318 members',
    ),
    ClubRowMock(
      icon: 'music',
      iconWidth: 20,
      iconHeight: 21,
      name: 'Campus Music Society',
      details: 'Music · 426 members',
    ),
  ];
  static const clubsBannerTitle = 'There’s a place for every interest.';
  static const clubsBannerBody = 'Explore a club. Find an event. Feel at home.';

  // Club details (page 17)
  static const detailsTitle = 'Club details';
  static const coverImage = 'innovation_summit.jpg';
  static const clubName = 'Innovation Society';
  static const clubCategory = 'Technology & entrepreneurship';
  static const members = '642';
  static const membersLabel = 'Members';
  static const events = '12';
  static const eventsLabel = 'Events';
  static const founded = '2021';
  static const foundedLabel = 'Founded';
  static const follow = 'Follow club';
  static const aboutTitle = 'Built for the curious';
  static const aboutBody =
      'We bring together thinkers, makers, and future founders. '
      'Join us for inspiring talks, hands-on sessions, '
      'and a community that builds together.';
  static const upcomingEvents = 'Upcoming events';
  static const seeAll = 'See all';
  static const eventDate = 'DEC 17 · 10:00 AM';
  static const eventTitle = 'Campus Innovation Summit';
  static const eventSubtitle = 'Innovation Society · Free';

  // Club profile (page 21)
  static const profileTitle = 'Club profile';
  static const preview = 'Preview';
  static const changeCover = 'Change cover photo';
  static const nameLabel = 'Club name';
  static const categoryLabel = 'Category';
  static const categories = [
    'Technology',
    'Arts',
    'Social',
    'Sports',
    'Career',
  ];
  static const aboutLabel = 'About your club';
  static const aboutValue =
      'We bring together thinkers, makers, and future founders.';
  static const emailLabel = 'Contact email';
  static const emailValue = 'innovation@northbridge.edu';
  static const linkLabel = 'Instagram or website';
  static const linkValue = '@northbridge.innovation';
  static const profileBannerTitle = 'Make a great first impression';
  static const profileBannerBody =
      'Your club profile is visible to all students at Northbridge University.';
  static const saveChanges = 'Save changes';
}
