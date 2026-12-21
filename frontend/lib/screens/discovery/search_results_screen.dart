import 'package:material_ui/material_ui.dart';

import '../../data/mock/discovery_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  int _selectedCategory = 0;

  void _openFilter() {
    Navigator.pushNamed(context, '/filter');
  }

  void _openEvent() {
    Navigator.pushNamed(context, '/event');
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: DiscoveryMock.searchResultsTitle,
      padding: const EdgeInsets.fromLTRB(25, 12, 25, 24),
      bottomBar: const StudentNavBar(index: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSearchField(
            initialValue: DiscoveryMock.searchInitialValue,
            hint: DiscoveryMock.searchHint,
            showFilter: true,
            onFilterTap: _openFilter,
          ),
          const SizedBox(height: 17),
          Wrap(
            spacing: 9,
            children: [
              for (var i = 0;
                  i < DiscoveryMock.searchCategories.length;
                  i++)
                AppChip(
                  DiscoveryMock.searchCategories[i],
                  selected: _selectedCategory == i,
                  onTap: () {
                    setState(() {
                      _selectedCategory = i;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                DiscoveryMock.resultsHeading,
                15,
                FontWeight.w700,
                AppColors.text,
              ),
              AppText(
                DiscoveryMock.resultsCount,
                11,
                FontWeight.w500,
                AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 15),
          for (final event in DiscoveryMock.searchResults) ...[
            EventTile(
              image: event['image']!,
              date: event['shortDate'] ?? event['date']!,
              title: event['title']!,
              subtitle: event['subtitle']!,
              onTap: _openEvent,
            ),
            const SizedBox(height: 13),
          ],
          const SizedBox(height: 12),
          const InfoBanner(
            title: DiscoveryMock.curiosityBannerTitle,
            body: DiscoveryMock.curiosityBannerBody,
          ),
        ],
      ),
    );
  }
}
