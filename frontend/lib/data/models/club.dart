/// The `club` object (Docs/API.md, section 5).
class Club {
  const Club({
    required this.clubId,
    required this.name,
    this.categoryId,
    this.category,
    this.description,
    this.contactEmail,
    this.socialLink,
    required this.memberCount,
    required this.eventCount,
    this.foundedYear,
    required this.isFollowing,
  });

  factory Club.fromJson(Map<String, dynamic> json) => Club(
    clubId: json['club_id'] as int,
    name: json['name'] as String,
    categoryId: json['category_id'] as int?,
    category: json['category'] as String?,
    description: json['description'] as String?,
    contactEmail: json['contact_email'] as String?,
    socialLink: json['social_link'] as String?,
    memberCount: json['member_count'] as int,
    eventCount: json['event_count'] as int,
    foundedYear: json['founded_year'] as int?,
    isFollowing: json['is_following'] as bool,
  );

  final int clubId;
  final String name;
  final int? categoryId;
  final String? category;
  final String? description;
  final String? contactEmail;
  final String? socialLink;

  /// Followers. The design calls them members.
  final int memberCount;

  /// Published events.
  final int eventCount;
  final int? foundedYear;

  /// Whether the logged-in user follows this club.
  final bool isFollowing;

  Club copyWith({bool? isFollowing, int? memberCount}) => Club(
    clubId: clubId,
    name: name,
    categoryId: categoryId,
    category: category,
    description: description,
    contactEmail: contactEmail,
    socialLink: socialLink,
    memberCount: memberCount ?? this.memberCount,
    eventCount: eventCount,
    foundedYear: foundedYear,
    isFollowing: isFollowing ?? this.isFollowing,
  );
}
