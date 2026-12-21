// Fixed text on the club and event screens. Clubs and events themselves come
// from the API.

/// The purple icon of a club. The design has icons for technology, arts and
/// music clubs only, so other clubs get the people icon.
class ClubIcon {
  const ClubIcon(this.name, this.width, this.height);

  final String name;
  final double width;
  final double height;
}

abstract final class ClubsMock {
  // Clubs (page 16)
  static const clubsTitle = 'Find your people';
  static const clubsHeading = 'Big interests.\nYour kind of community.';
  static const searchHint = 'Search clubs';

  /// The first chip. The other chips are the categories from the server.
  static const allClubs = 'All clubs';
  static const listTitle = 'Clubs on campus';
  static String clubCount(int count) =>
      count == 1 ? '1 club' : '$count clubs';
  static String memberCount(int count) =>
      count == 1 ? '1 member' : '$count members';

  /// "Technology · 642 members", or only the members without a category.
  static String clubDetails(String? category, int members) => category == null
      ? memberCount(members)
      : '$category · ${memberCount(members)}';
  static ClubIcon iconFor(String? category) {
    final name = (category ?? '').toLowerCase();
    if (name.contains('tech')) return const ClubIcon('code', 24, 20);
    if (name.contains('art') || name.contains('design')) {
      return const ClubIcon('pencil', 19, 20);
    }
    if (name.contains('music')) return const ClubIcon('music', 20, 21);
    return const ClubIcon('users', 22, 20);
  }

  static const clubsBannerTitle = 'There’s a place for every interest.';
  static const clubsBannerBody = 'Explore a club. Find an event. Feel at home.';

  // Club details (page 17)
  static const detailsTitle = 'Club details';
  static const coverImage = 'innovation_summit.jpg';
  static const membersLabel = 'Members';
  static const eventsLabel = 'Events';
  static const foundedLabel = 'Founded';
  static const unknownYear = '–';
  static const follow = 'Follow club';

  /// Not in the design, which has no "following" state.
  static const following = 'Following';
  static const aboutTitle = 'Built for the curious';
  static const upcomingEvents = 'Upcoming events';
  static const seeAll = 'See all';
  static const clubNotFound = 'This club could not be opened';

  /// "Innovation Society · Free" under an event.
  static String eventSubtitle(String clubName, double price) {
    if (price == 0) return '$clubName · Free';
    final shown = price == price.roundToDouble()
        ? price.toStringAsFixed(0)
        : price.toStringAsFixed(2);
    return '$clubName · $shown';
  }

  // Club profile (page 21)
  static const profileTitle = 'Club profile';
  static const preview = 'Preview';
  static const changeCover = 'Change cover photo';
  static const nameLabel = 'Club name';
  static const nameHint = 'Your club’s name';
  static const categoryLabel = 'Category';
  static const clubCategoryHint = 'Choose a category';
  static const aboutLabel = 'About your club';
  static const aboutHint = 'What does your club do?';
  static const emailLabel = 'Contact email';
  static const emailHint = 'club@university.edu';
  static const linkLabel = 'Instagram or website';
  static const linkHint = '@yourclub or a link';
  static const profileSaved = 'Club profile saved';
  static const notClubMember = 'Your account is not linked to a club yet';
  static String profileBannerFor(String university) =>
      'Your club profile is visible to all students at $university.';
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
