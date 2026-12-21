import 'package:material_ui/material_ui.dart';

import '../../data/mock/discovery_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class FilterEventsScreen extends StatefulWidget {
  const FilterEventsScreen({super.key});

  @override
  State<FilterEventsScreen> createState() => _FilterEventsScreenState();
}

class _FilterEventsScreenState extends State<FilterEventsScreen> {
  int _selectedCategory = 1;
  int _selectedTime = 2;
  int _selectedClub = 1;

  DateTimeRange _dateRange = DateTimeRange(
    start: DateTime(2026, 12, 14),
    end: DateTime(2026, 12, 20),
  );

  void _resetFilters() {
    setState(() {
      _selectedCategory = 1;
      _selectedTime = 2;
      _selectedClub = 1;
      _dateRange = DateTimeRange(
        start: DateTime(2026, 12, 14),
        end: DateTime(2026, 12, 20),
      );
    });
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}';
  }

  Future<void> _pickDateRange() async {
    final selected = await showDateRangePicker(
      context: context,
      initialDateRange: _dateRange,
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2028, 12, 31),
    );

    if (selected != null && mounted) {
      setState(() {
        _dateRange = selected;
      });
    }
  }

  Widget _clubOption(int index) {
    final selected = _selectedClub == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedClub = index;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            Container(
              width: 19,
              height: 19,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.border,
                  width: selected ? 6 : 1.5,
                ),
              ),
            ),
            const SizedBox(width: 12),
            AppText(
              DiscoveryMock.clubs[index],
              13,
              selected ? FontWeight.w600 : FontWeight.w400,
              AppColors.text,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: DiscoveryMock.filterTitle,
      trailing: GestureDetector(
        onTap: _resetFilters,
        child: const AppText('Reset', 13, FontWeight.w600, AppColors.primary),
      ),
      padding: const EdgeInsets.fromLTRB(25, 18, 25, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            DiscoveryMock.filterHeading,
            22,
            FontWeight.w700,
            AppColors.text,
          ),
          const SizedBox(height: 7),
          AppText(
            DiscoveryMock.filterDescription,
            13,
            FontWeight.w400,
            AppColors.textMuted,
          ),
          const SizedBox(height: 27),

          AppText('Category', 15, FontWeight.w700, AppColors.text),
          const SizedBox(height: 13),
          Wrap(
            spacing: 8,
            runSpacing: 9,
            children: [
              for (var i = 0; i < DiscoveryMock.filterCategories.length; i++)
                AppChip(
                  DiscoveryMock.filterCategories[i],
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

          AppText('When', 15, FontWeight.w700, AppColors.text),
          const SizedBox(height: 13),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < DiscoveryMock.filterTimes.length; i++)
                AppChip(
                  DiscoveryMock.filterTimes[i],
                  selected: _selectedTime == i,
                  onTap: () {
                    setState(() {
                      _selectedTime = i;
                    });
                  },
                ),
            ],
          ),

          const SizedBox(height: 15),

          GestureDetector(
            onTap: _pickDateRange,
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
              child: Row(
                children: [
                  const AppIcon(
                    'calendar',
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: AppText(
                      '${_formatDate(_dateRange.start)} – ${_formatDate(_dateRange.end)}, ${_dateRange.end.year}',
                      13,
                      FontWeight.w500,
                      AppColors.text,
                    ),
                  ),
                  const AppIcon(
                    'chevron_right',
                    size: 17,
                    color: AppColors.iconMuted,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 25),

          AppText('Organized by', 15, FontWeight.w700, AppColors.text),
          const SizedBox(height: 8),

          for (var i = 0; i < DiscoveryMock.clubs.length; i++) _clubOption(i),

          const SizedBox(height: 24),

          AppButton(
            DiscoveryMock.showEventsLabel,
            onPressed: () {
              Navigator.pushNamed(context, '/search');
            },
          ),
        ],
      ),
    );
  }
}
