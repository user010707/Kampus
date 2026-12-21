import 'package:material_ui/material_ui.dart';

import '../../data/mock/discovery_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  int _selectedCategory = 0;

  void _openSearch() {
    Navigator.pushNamed(context, '/search');
  }

  void _openEvent() {
    Navigator.pushNamed(context, '/event');
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      showBack: false,
      padding: const EdgeInsets.fromLTRB(25, 12, 25, 24),
      bottomBar: const StudentNavBar(index: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                DiscoveryMock.universityName,
                10,
                FontWeight.w700,
                AppColors.primary,
              ),
              const AppIcon(
                'bell',
                size: 19,
                color: AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 17),
          AppText(
            DiscoveryMock.greeting,
            23,
            FontWeight.w700,
            AppColors.text,
          ),
          const SizedBox(height: 18),
          AppSearchField(
            hint: DiscoveryMock.searchHint,
            onTap: _openSearch,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 9,
            children: [
              for (var i = 0;
                  i < DiscoveryMock.discoverCategories.length;
                  i++)
                AppChip(
                  DiscoveryMock.discoverCategories[i],
                  selected: _selectedCategory == i,
                  onTap: () {
                    setState(() {
                      _selectedCategory = i;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 27),
          SectionHeader(
            DiscoveryMock.spotlightTitle,
            action: 'See all',
            onAction: _openSearch,
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _openEvent,
            child: AppCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Image.asset(
                      'assets/images/${DiscoveryMock.summit['image']}',
                      width: double.infinity,
                      height: 165,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 13),
                  AppText(
                    DiscoveryMock.summit['date']!,
                    10,
                    FontWeight.w600,
                    AppColors.primary,
                  ),
                  const SizedBox(height: 7),
                  AppText(
                    DiscoveryMock.summit['title']!,
                    17,
                    FontWeight.w700,
                    AppColors.text,
                  ),
                  const SizedBox(height: 6),
                  AppText(
                    DiscoveryMock.summit['subtitle']!,
                    11,
                    FontWeight.w400,
                    AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 25),
          SectionHeader(
            DiscoveryMock.comingUpTitle,
            action: 'View all',
            onAction: _openSearch,
          ),
          const SizedBox(height: 13),
          EventTile(
            image: DiscoveryMock.designJam['image']!,
            date: DiscoveryMock.designJam['date']!,
            title: DiscoveryMock.designJam['title']!,
            subtitle: DiscoveryMock.designJam['subtitle']!,
            onTap: _openEvent,
          ),
        ],
      ),
    );
  }
}
