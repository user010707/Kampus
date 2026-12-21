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

  // Create an event (page 22). Category and Save changes are shared above.
  static const createTitle = 'Create an event';
  static const saveDraft = 'Save draft';
  static const addCover = 'Add an event cover';
  static const coverSize = '1200 × 600 px';
  static const eventTitleLabel = 'Event title';
  static const eventTitleHint = 'Give your event a great name';
  static const descriptionLabel = 'Description';
  static const descriptionHint = 'What will students love about this event?';
  static const categoryHint = 'Choose a category';
  static const dateLabel = 'Date';
  static const dateHint = 'Select date';
  static const timeLabel = 'Time';
  static const timeHint = 'Start – end';
  static const venueLabel = 'Venue';
  static const venueHint = 'Building, room, or meeting link';
  static const capacityLabel = 'Capacity';
  static const capacityHint = 'Number of spots';
  static const admissionLabel = 'Admission';
  static const admissionOptions = ['Free entry'];
  static const createNote = 'Published events are visible to your university.';
  static const publish = 'Publish event';

  // Messages for problems the form finds before sending.
  static const needDate = 'Choose a date for the event';
  static const needTime = 'Choose a start and end time';
  static const capacityNotNumber = 'Capacity must be a number';

  // Edit event (page 23)
  static const editTitle = 'Edit event';
  static const cancel = 'Cancel';
  static String capacityValue(int capacity) => '$capacity students';
  static String editNote(int registered) => registered == 1
      ? '1 student will be notified of important changes.'
      : '$registered students will be notified of important changes.';

  // Manage events (page 24)
  static const manageTitle = 'Manage events';
  static const createEvent = '+  Create event';
  static const manageTabs = ['Published', 'Drafts', 'Past'];

  /// The `status` value the backend expects for each tab above.
  static const manageTabStatuses = ['published', 'draft', 'past'];
  static const statusBadges = {
    'published': 'Published',
    'draft': 'Draft',
    'completed': 'Completed',
    'cancelled': 'Cancelled',
  };
  static const editEvent = 'Edit event';
  static const students = 'Students';
  static const noClub = 'Your account is not linked to a club yet';

  /// Events have no cover photo yet (Docs/API.md, open question 6), so the
  /// cards take turns using the design's photos.
  static const eventCovers = ['innovation_summit.jpg', 'design_workshop.jpg'];
  static String registered(int count, int? capacity) => capacity == null
      ? '$count registered'
      : '$count / $capacity registered';

  // Delete event (page 25)
  static const deleteTitle = 'Delete event';
  static const deleteHeading = 'Delete this event?';
  static String deleteBody(int registered) =>
      'This will permanently remove the event and invalidate all $registered '
      'registered students’ tickets.';
  static const deleteWarningTitle = 'This action can’t be undone.';
  static const deleteWarningBody =
      'Registered students will receive a cancellation notification.';
  static const keepEvent = 'Keep event';
  static const deleteEvent = 'Delete event';
  // The footer is split around the "Edit your event" link. The line break is
  // where the design has it: without it "without" would fit on line one.
  static const deleteFooterStart = 'Need to update the details instead? ';
  static const deleteFooterLink = 'Edit your event';
  static const deleteFooterEnd = '\nwithout losing registrations.';
}
