class ClubModel {
  final int id;
  final String name;
  final String category;
  final String description;
  final String? contactEmail;
  final String? socialLink;
  final int memberCount;
  final int eventCount;
  final int? foundedYear;
  final bool isFollowing;

  const ClubModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    this.contactEmail,
    this.socialLink,
    this.memberCount = 0,
    this.eventCount = 0,
    this.foundedYear,
    this.isFollowing = false,
  });

  factory ClubModel.fromJson(Map<String, dynamic> json) => ClubModel(
        id: json['club_id'] as int,
        name: json['name'] as String,
        category: (json['category'] ?? '') as String,
        description: (json['description'] ?? '') as String,
        contactEmail: json['contact_email'] as String?,
        socialLink: json['social_link'] as String?,
        memberCount: (json['member_count'] ?? 0) as int,
        eventCount: (json['event_count'] ?? 0) as int,
        foundedYear: json['founded_year'] as int?,
        isFollowing: json['is_following'] == true || json['is_following'] == 1,
      );

  ClubModel copyWith({bool? isFollowing}) => ClubModel(
        id: id,
        name: name,
        category: category,
        description: description,
        contactEmail: contactEmail,
        socialLink: socialLink,
        memberCount: memberCount,
        eventCount: eventCount,
        foundedYear: foundedYear,
        isFollowing: isFollowing ?? this.isFollowing,
      );
}