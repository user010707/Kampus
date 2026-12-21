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
}
