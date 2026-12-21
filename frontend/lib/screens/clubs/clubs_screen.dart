import 'package:material_ui/material_ui.dart';

import '../../data/mock/clubs_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// Page 16. The Clubs tab.
class ClubsScreen extends StatefulWidget {
  const ClubsScreen({super.key});

  @override
  State<ClubsScreen> createState() => _ClubsScreenState();
}

class _ClubsScreenState extends State<ClubsScreen> {
  int _selectedChip = 0;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: ClubsMock.clubsTitle,
      bottomBar: const StudentNavBar(index: 2),
      // Material's default text style has a taller line height than the design.
      // An empty style lets Inter use its own.
      child: DefaultTextStyle(
        style: const TextStyle(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 17.7),
            const AppText(
              ClubsMock.clubsHeading,
              26,
              FontWeight.w700,
              AppColors.text,
              lineHeight: 38,
            ),
            const SizedBox(height: 17.3),
            const AppSearchField(hint: ClubsMock.searchHint, showFilter: true),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < ClubsMock.chips.length; i++)
                  AppChip(
                    ClubsMock.chips[i],
                    selected: i == _selectedChip,
                    onTap: () => setState(() => _selectedChip = i),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            const SectionHeader(
              ClubsMock.listTitle,
              action: ClubsMock.listCount,
            ),
            const SizedBox(height: 18.4),
            for (final club in ClubsMock.clubs) ...[
              _ClubRow(
                club,
                onTap: () => Navigator.pushNamed(context, '/club'),
              ),
              const SizedBox(height: 16),
            ],
            const InfoBanner(
              title: ClubsMock.clubsBannerTitle,
              body: ClubsMock.clubsBannerBody,
              height: 75,
            ),
          ],
        ),
      ),
    );
  }
}

class _ClubRow extends StatelessWidget {
  const _ClubRow(this.club, {required this.onTap});

  final ClubRowMock club;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AppCard(
        height: 74,
        padding: const EdgeInsets.fromLTRB(14, 14, 17, 14),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: AppIcon(
                club.icon,
                size: club.iconWidth,
                height: club.iconHeight,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppText(
                    club.name,
                    14,
                    FontWeight.w600,
                    AppColors.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 7),
                  AppText(
                    club.details,
                    11,
                    FontWeight.w400,
                    AppColors.textMuted,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const AppIcon(
              'chevron_right',
              size: 9,
              height: 13,
              color: AppColors.iconMuted,
            ),
          ],
        ),
      ),
    );
  }
}
