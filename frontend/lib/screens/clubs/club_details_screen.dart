import 'package:material_ui/material_ui.dart';

import '../../data/mock/clubs_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// Page 17. Opened from the Clubs list and from Preview on Club profile.
class ClubDetailsScreen extends StatelessWidget {
  const ClubDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: ClubsMock.detailsTitle,
      bottomBar: const StudentNavBar(index: 2),
      // Material's default text style has a taller line height than the design.
      // An empty style lets Inter use its own.
      child: DefaultTextStyle(
        style: const TextStyle(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 19),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/images/${ClubsMock.coverImage}',
                height: 145,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 18),
            const _ClubHeading(),
            const SizedBox(height: 17.5),
            const _Stats(),
            const SizedBox(height: 16),
            // No "Following" state was designed, so tapping changes nothing.
            AppButton(ClubsMock.follow, onPressed: () {}),
            const SizedBox(height: 18),
            const SectionHeader(ClubsMock.aboutTitle),
            const SizedBox(height: 17.8),
            Text(
              ClubsMock.aboutBody,
              // The second line is 1 px wider than the page, so tighten it a
              // little to keep the line breaks of the design.
              style: appText(
                13,
                FontWeight.w400,
                AppColors.textMuted,
                lineHeight: 19,
              ).copyWith(letterSpacing: -0.03),
            ),
            const SizedBox(height: 18.6),
            SectionHeader(
              ClubsMock.upcomingEvents,
              action: ClubsMock.seeAll,
              onAction: () {},
            ),
            const SizedBox(height: 18.4),
            EventTile(
              image: ClubsMock.coverImage,
              date: ClubsMock.eventDate,
              title: ClubsMock.eventTitle,
              subtitle: ClubsMock.eventSubtitle,
              onTap: () => Navigator.pushNamed(context, '/event'),
            ),
          ],
        ),
      ),
    );
  }
}

/// The large club icon with the name and category next to it.
class _ClubHeading extends StatelessWidget {
  const _ClubHeading();

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 9),
          child: AppIcon(
            'code_large',
            size: 37,
            height: 31,
            color: AppColors.primary,
          ),
        ),
        SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(ClubsMock.clubName, 23, FontWeight.w700, AppColors.text),
              SizedBox(height: 7.2),
              AppText(
                ClubsMock.clubCategory,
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
  const _Stats();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      height: 81,
      padding: EdgeInsets.fromLTRB(16, 18, 0, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 107,
            child: _Stat(ClubsMock.members, ClubsMock.membersLabel),
          ),
          Expanded(
            flex: 107,
            child: _Stat(ClubsMock.events, ClubsMock.eventsLabel),
          ),
          Expanded(
            flex: 113,
            child: _Stat(ClubsMock.founded, ClubsMock.foundedLabel),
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
