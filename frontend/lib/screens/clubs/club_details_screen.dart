import 'package:material_ui/material_ui.dart';

import '../../data/mock/clubs_mock.dart';
import '../../data/models/club.dart';
import '../../data/models/event.dart';
import '../../services/api_client.dart';
import '../../routes.dart';
import '../../services/clubs_api.dart';
import '../../services/discovery_api.dart';
import '../../services/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

/// Page 17. Opened with the club's id (an `int`) as the route's arguments,
/// from the Clubs list and from Preview on Club profile. Without one it shows
/// the representative's own club.
///
/// Loads `GET /clubs/<id>` and the club's next events from
/// `GET /events?club_id=<id>`. Follow club sends
/// `POST /clubs/<id>/follow`, or `DELETE` to stop following.
class ClubDetailsScreen extends StatefulWidget {
  const ClubDetailsScreen({super.key});

  @override
  State<ClubDetailsScreen> createState() => _ClubDetailsScreenState();
}

class _ClubDetailsScreenState extends State<ClubDetailsScreen> {
  Club? _club;
  List<Event> _events = const [];
  bool _started = false;
  bool _following = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final clubId =
        ModalRoute.of(context)?.settings.arguments as int? ??
        Session.user.value?.clubId;
    // After the first frame, so a message can be shown straight away.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load(clubId);
    });
  }

  Future<void> _load(int? clubId) async {
    if (clubId == null) {
      showMessage(context, ClubsMock.clubNotFound);
      Navigator.maybePop(context);
      return;
    }
    try {
      final club = ClubsApi.club(clubId);
      final events = ClubsApi.upcomingEvents(clubId);
      final loaded = await club;
      if (mounted) setState(() => _club = loaded);
      final upcoming = await events;
      if (mounted) setState(() => _events = upcoming);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  Future<void> _toggleFollow() async {
    final club = _club;
    if (club == null || _following) return;
    setState(() => _following = true);
    try {
      final updated = club.isFollowing
          ? await ClubsApi.unfollow(club)
          : await ClubsApi.follow(club);
      if (mounted) setState(() => _club = updated);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _following = false);
    }
  }

  /// Students get all of the club's upcoming events on Search results; the
  /// club's representative gets Manage events instead.
  void _seeAll(Club club) {
    final user = Session.user.value;
    if (user?.role == 'club_representative') {
      if (user?.clubId == club.clubId) {
        Navigator.pushNamed(context, Routes.manageEvents);
      }
      return;
    }
    Navigator.pushNamed(
      context,
      Routes.search,
      arguments: EventFilter(clubId: club.clubId, clubName: club.name),
    );
  }

  @override
  Widget build(BuildContext context) {
    final club = _club;
    return AppPage(
      title: ClubsMock.detailsTitle,
      bottomBar: const StudentNavBar(index: 2),
      // Nothing to show until the club has loaded: no loading state was
      // designed.
      child: club == null ? const SizedBox.shrink() : _body(context, club),
    );
  }

  Widget _body(BuildContext context, Club club) {
    final about = club.description ?? '';
    // Material's default text style has a taller line height than the design.
    // An empty style lets Inter use its own.
    return DefaultTextStyle(
      style: const TextStyle(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 19),
          // Clubs have no cover photo yet, so every club shows the design's.
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              'assets/images/${ClubsMock.coverImage}',
              height: 145,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 18),
          _ClubHeading(club),
          const SizedBox(height: 17.5),
          _Stats(club),
          const SizedBox(height: 16),
          if (club.isFollowing)
            AppButton(
              ClubsMock.following,
              style: AppButtonStyle.secondary,
              onPressed: _toggleFollow,
            )
          else
            AppButton(ClubsMock.follow, onPressed: _toggleFollow),
          if (about.isNotEmpty) ...[
            const SizedBox(height: 18),
            const SectionHeader(ClubsMock.aboutTitle),
            const SizedBox(height: 17.8),
            Text(
              about,
              // The design's second line is 1 px wider than the page, so
              // tighten it a little to keep its line breaks.
              style: appText(
                13,
                FontWeight.w400,
                AppColors.textMuted,
                lineHeight: 19,
              ).copyWith(letterSpacing: -0.03),
            ),
          ],
          if (_events.isNotEmpty) ...[
            const SizedBox(height: 18.6),
            SectionHeader(
              ClubsMock.upcomingEvents,
              action: ClubsMock.seeAll,
              onAction: () => _seeAll(club),
            ),
            for (final event in _events) ...[
              const SizedBox(height: 18.4),
              EventTile(
                image: ClubsMock.coverImage,
                date: formatEventCardDate(event.eventDate),
                title: event.title,
                subtitle: ClubsMock.eventSubtitle(event.clubName, event.price),
                onTap: () => Navigator.pushNamed(
                  context,
                  '/event',
                  arguments: event.eventId,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// The large club icon with the name and category next to it.
class _ClubHeading extends StatelessWidget {
  const _ClubHeading(this.club);

  final Club club;

  @override
  Widget build(BuildContext context) {
    final icon = ClubsMock.iconFor(club.category);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 9),
          // The design has a large version of the code icon only. The others
          // are scaled up into the same 37 x 31 box.
          child: AppIcon(
            icon.name == 'code' ? 'code_large' : icon.name,
            size: 37,
            height: 31,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(club.name, 23, FontWeight.w700, AppColors.text),
              const SizedBox(height: 7.2),
              AppText(
                club.category ?? '',
                12,
                FontWeight.w400,
                AppColors.textMuted,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The white card with members, events and founding year.
class _Stats extends StatelessWidget {
  const _Stats(this.club);

  final Club club;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      height: 81,
      padding: const EdgeInsets.fromLTRB(16, 18, 0, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 107,
            child: _Stat('${club.memberCount}', ClubsMock.membersLabel),
          ),
          Expanded(
            flex: 107,
            child: _Stat('${club.eventCount}', ClubsMock.eventsLabel),
          ),
          Expanded(
            flex: 113,
            child: _Stat(
              club.foundedYear?.toString() ?? ClubsMock.unknownYear,
              ClubsMock.foundedLabel,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(value, 21, FontWeight.w700, AppColors.text, maxLines: 1),
        const SizedBox(height: 6.6),
        AppText(label, 11, FontWeight.w400, AppColors.textMuted, maxLines: 1),
      ],
    );
  }
}
