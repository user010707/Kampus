import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/mock/clubs_mock.dart';
import '../../data/models/club.dart';
import '../../services/api_client.dart';
import '../../services/clubs_api.dart';
import '../../services/events_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

/// Page 16. The Clubs tab. Loads `GET /clubs`, filtered by the search text
/// and the selected category chip. The chips are the categories from
/// `GET /categories`.
class ClubsScreen extends StatefulWidget {
  const ClubsScreen({super.key});

  @override
  State<ClubsScreen> createState() => _ClubsScreenState();
}

class _ClubsScreenState extends State<ClubsScreen> {
  List<String> _categories = const [];

  /// null means All clubs.
  String? _category;
  String _search = '';
  List<Club> _clubs = const [];
  Timer? _searchDelay;

  // Counts loads, so an older answer can't replace a newer one.
  int _load = 0;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadClubs();
  }

  @override
  void dispose() {
    _searchDelay?.cancel();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final names = await EventsApi.categories();
      if (mounted) setState(() => _categories = names);
    } on ApiException {
      // The clubs request shows the same problem, so stay quiet here.
    }
  }

  Future<void> _loadClubs() async {
    final load = ++_load;
    try {
      final clubs = await ClubsApi.clubs(search: _search, category: _category);
      if (mounted && load == _load) setState(() => _clubs = clubs);
    } on ApiException catch (e) {
      if (mounted && load == _load) showMessage(context, e.message);
    }
  }

  void _searchChanged(String text) {
    _searchDelay?.cancel();
    // Wait until typing pauses instead of asking on every letter.
    _searchDelay = Timer(const Duration(milliseconds: 300), () {
      _search = text.trim();
      _loadClubs();
    });
  }

  void _selectCategory(String? category) {
    if (category == _category) return;
    setState(() => _category = category);
    _loadClubs();
  }

  Future<void> _openClub(Club club) async {
    await Navigator.pushNamed(context, '/club', arguments: club.clubId);
    // Following there changes the member count shown here.
    if (mounted) _loadClubs();
  }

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
            // The filter icon has no page of its own yet, so it does nothing.
            AppSearchField(
              hint: ClubsMock.searchHint,
              showFilter: true,
              onChanged: _searchChanged,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                AppChip(
                  ClubsMock.allClubs,
                  selected: _category == null,
                  onTap: () => _selectCategory(null),
                ),
                for (final name in _categories)
                  AppChip(
                    name,
                    selected: name == _category,
                    onTap: () => _selectCategory(name),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            SectionHeader(
              ClubsMock.listTitle,
              action: ClubsMock.clubCount(_clubs.length),
            ),
            const SizedBox(height: 18.4),
            for (final club in _clubs) ...[
              _ClubRow(club, onTap: () => _openClub(club)),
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

  final Club club;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = ClubsMock.iconFor(club.category);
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
                icon.name,
                size: icon.width,
                height: icon.height,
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
                    ClubsMock.clubDetails(club.category, club.memberCount),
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
