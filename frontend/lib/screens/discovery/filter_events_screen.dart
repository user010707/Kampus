import 'package:material_ui/material_ui.dart';

import '../../data/mock/discovery_mock.dart';
import '../../data/models/club.dart';
import '../../services/api_client.dart';
import '../../services/clubs_api.dart';
import '../../services/discovery_api.dart';
import '../../services/events_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

/// Page 10. Opened with the current [EventFilter]; "Show N events" goes back
/// with the new one. Categories come from `GET /categories`, clubs from
/// `GET /clubs`, and N from `GET /events` with the choices made here.
class FilterEventsScreen extends StatefulWidget {
  const FilterEventsScreen({super.key});

  @override
  State<FilterEventsScreen> createState() => _FilterEventsScreenState();
}

/// The "When" chips. [custom] is a range picked on the date row.
enum _When { any, today, week, custom }

class _FilterEventsScreenState extends State<FilterEventsScreen> {
  EventFilter _incoming = const EventFilter();
  List<String> _categories = const [];
  List<Club> _clubs = const [];

  String? _category;
  _When _when = _When.any;
  DateTimeRange? _customRange;
  Club? _club;
  int? _clubId;

  int? _count;
  int _load = 0;

  static DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Today until Sunday. Earlier days of the week are over.
  static DateTimeRange get _thisWeek => DateTimeRange(
    start: _today,
    end: _today.add(Duration(days: DateTime.sunday - _today.weekday)),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final argument = ModalRoute.of(context)?.settings.arguments;
      if (argument is EventFilter) _start(argument);
      _loadChoices();
      _recount();
    });
  }

  void _start(EventFilter filter) {
    _incoming = filter;
    _category = filter.category;
    _clubId = filter.clubId;
    final from = filter.dateFrom;
    final to = filter.dateTo;
    final week = _thisWeek;
    setState(() {
      if (from == null && to == null) {
        _when = _When.any;
      } else if (from == _today && to == _today) {
        _when = _When.today;
      } else if (from == week.start && to == week.end) {
        _when = _When.week;
      } else if (from != null && to != null) {
        _when = _When.custom;
        _customRange = DateTimeRange(start: from, end: to);
      }
    });
  }

  Future<void> _loadChoices() async {
    try {
      final results = await Future.wait([
        EventsApi.categories(),
        ClubsApi.clubs(),
      ]);
      if (!mounted) return;
      setState(() {
        _categories = results[0] as List<String>;
        _clubs = results[1] as List<Club>;
        _club = _clubs.where((c) => c.clubId == _clubId).firstOrNull;
      });
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  DateTimeRange? get _range => switch (_when) {
    _When.any => null,
    _When.today => DateTimeRange(start: _today, end: _today),
    _When.week => _thisWeek,
    _When.custom => _customRange,
  };

  EventFilter get _filter => _incoming.copyWith(
    category: () => _category,
    clubId: () => _clubId,
    clubName: () => _club?.name,
    dateFrom: () => _range?.start,
    dateTo: () => _range?.end,
  );

  /// How many events the button shows.
  Future<void> _recount() async {
    final load = ++_load;
    try {
      final events = await DiscoveryApi.events(_filter, limit: 200);
      if (mounted && load == _load) setState(() => _count = events.length);
    } on ApiException catch (e) {
      if (mounted && load == _load) showMessage(context, e.message);
    }
  }

  void _change(VoidCallback change) {
    setState(change);
    _recount();
  }

  void _resetFilters() => _change(() {
    _category = null;
    _when = _When.any;
    _customRange = null;
    _club = null;
    _clubId = null;
  });

  String _formatDate(DateTime date) =>
      '${DiscoveryMock.monthShort(date.month)} ${date.day}';

  String get _rangeText {
    final range = _range;
    if (range == null) return DiscoveryMock.anyDate;
    if (range.start == range.end) {
      return '${_formatDate(range.start)}, ${range.start.year}';
    }
    return '${_formatDate(range.start)} – ${_formatDate(range.end)}, '
        '${range.end.year}';
  }

  Future<void> _pickDateRange() async {
    final selected = await showDateRangePicker(
      context: context,
      initialDateRange: _range ?? _thisWeek,
      firstDate: DateTime(_today.year - 1),
      lastDate: DateTime(_today.year + 3, 12, 31),
    );
    if (selected != null && mounted) {
      _change(() {
        _when = _When.custom;
        _customRange = DateTimeRange(
          start: DateUtils.dateOnly(selected.start),
          end: DateUtils.dateOnly(selected.end),
        );
      });
    }
  }

  Widget _clubOption(String label, Club? club) {
    final selected = _clubId == club?.clubId;

    // As drawn: a white card per club, with the radio on the right.
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _change(() {
          _club = club;
          _clubId = club?.clubId;
        }),
        child: AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
          child: Row(
            children: [
              Expanded(
                child: AppText(
                  label,
                  13,
                  FontWeight.w400,
                  AppColors.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.primary : null,
                  border: selected
                      ? null
                      : Border.all(color: AppColors.textMuted, width: 1.3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryChips = [null, ..._categories];
    const times = [_When.any, _When.today, _When.week];
    return AppPage(
      title: DiscoveryMock.filterTitle,
      trailing: GestureDetector(
        onTap: _resetFilters,
        child: const AppText(
          DiscoveryMock.reset,
          13,
          FontWeight.w600,
          AppColors.primary,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(25, 18, 25, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            DiscoveryMock.filterHeading,
            22,
            FontWeight.w700,
            AppColors.text,
          ),
          const SizedBox(height: 7),
          const AppText(
            DiscoveryMock.filterDescription,
            13,
            FontWeight.w400,
            AppColors.textMuted,
          ),
          const SizedBox(height: 27),

          const AppText(
            DiscoveryMock.categoryLabel,
            15,
            FontWeight.w700,
            AppColors.text,
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 8,
            runSpacing: 9,
            children: [
              for (final category in categoryChips)
                AppChip(
                  category ?? DiscoveryMock.allCategories,
                  selected: _category == category,
                  onTap: () => _change(() => _category = category),
                ),
            ],
          ),

          const SizedBox(height: 25),

          const AppText(
            DiscoveryMock.whenLabel,
            15,
            FontWeight.w700,
            AppColors.text,
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < times.length; i++)
                AppChip(
                  DiscoveryMock.filterTimes[i],
                  selected: _when == times[i],
                  onTap: () => _change(() => _when = times[i]),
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
                  const AppIcon('calendar', size: 17, color: AppColors.primary),
                  const SizedBox(width: 13),
                  Expanded(
                    child: AppText(
                      _rangeText,
                      13,
                      FontWeight.w400,
                      AppColors.text,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 25),

          const AppText(
            DiscoveryMock.organizedBy,
            15,
            FontWeight.w700,
            AppColors.text,
          ),
          const SizedBox(height: 14),

          _clubOption(DiscoveryMock.allClubs, null),
          for (final club in _clubs) _clubOption(club.name, club),

          const SizedBox(height: 4),

          AppButton(
            _count == null ? '' : DiscoveryMock.showEvents(_count!),
            onPressed: () => Navigator.pop(context, _filter),
          ),
        ],
      ),
    );
  }
}
