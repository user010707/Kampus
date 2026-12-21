import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/mock/discovery_mock.dart';
import '../../data/models/event.dart';
import '../../routes.dart';
import '../../services/api_client.dart';
import '../../services/discovery_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

/// Page 9. Loads `GET /events` with what is typed, the chip, and the choices
/// made on Filter events. Can be opened with an [EventFilter] argument.
///
/// With [saved], it lists `GET /events/saved` instead (Profile's "Saved
/// events"), with no search field or chips.
class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key, this.saved = false});

  final bool saved;

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  int _selectedCategory = 0;
  EventFilter _filter = const EventFilter();
  List<Event>? _events;
  Timer? _typing;

  // The search field is rebuilt with a new key when Filter events changes
  // the filter, so it shows the filter's search text.
  int _fieldVersion = 0;
  int _load = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final argument = ModalRoute.of(context)?.settings.arguments;
      if (argument is EventFilter) setState(() => _filter = argument);
      _reload();
    });
  }

  @override
  void dispose() {
    _typing?.cancel();
    super.dispose();
  }

  /// The filter with the chip on top: this month, or free only.
  EventFilter get _effectiveFilter {
    switch (_selectedCategory) {
      case 1:
        final now = DateTime.now();
        return _filter.copyWith(
          dateFrom: () => DateTime(now.year, now.month, now.day),
          dateTo: () => DateTime(now.year, now.month + 1, 0),
        );
      case 2:
        return _filter.copyWith(free: true);
      default:
        return _filter;
    }
  }

  Future<void> _reload() async {
    final load = ++_load;
    try {
      final events = widget.saved
          ? await DiscoveryApi.saved()
          : await DiscoveryApi.events(_effectiveFilter);
      if (mounted && load == _load) setState(() => _events = events);
    } on ApiException catch (e) {
      if (mounted && load == _load) showMessage(context, e.message);
    }
  }

  void _onSearchChanged(String text) {
    _filter = _filter.copyWith(search: text);
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 300), _reload);
  }

  void _selectChip(int index) {
    if (index == _selectedCategory) return;
    setState(() => _selectedCategory = index);
    _reload();
  }

  Future<void> _openFilter() async {
    final result = await Navigator.pushNamed(
      context,
      Routes.filter,
      arguments: _filter,
    );
    if (!mounted || result is! EventFilter) return;
    setState(() {
      _filter = result;
      _selectedCategory = 0;
      _fieldVersion++;
    });
    _reload();
  }

  Future<void> _openEvent(Event event) async {
    await Navigator.pushNamed(context, Routes.event, arguments: event.eventId);
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final events = _events;
    final saved = widget.saved;
    return AppPage(
      title: saved
          ? DiscoveryMock.savedTitle
          : DiscoveryMock.searchResultsTitle,
      padding: const EdgeInsets.fromLTRB(25, 12, 25, 24),
      bottomBar: StudentNavBar(index: saved ? 3 : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!saved) ...[
            AppSearchField(
              key: ValueKey(_fieldVersion),
              initialValue: _filter.search,
              hint: DiscoveryMock.searchHint,
              showFilter: true,
              onFilterTap: _openFilter,
              onChanged: _onSearchChanged,
            ),
            const SizedBox(height: 17),
            Wrap(
              spacing: 9,
              children: [
                for (var i = 0; i < DiscoveryMock.searchCategories.length; i++)
                  AppChip(
                    DiscoveryMock.searchCategories[i],
                    selected: _selectedCategory == i,
                    onTap: () => _selectChip(i),
                  ),
              ],
            ),
          ],
          if (events != null) ...[
            SizedBox(height: saved ? 8 : 25),
            Row(
              children: [
                Expanded(
                  child: AppText(
                    saved
                        ? DiscoveryMock.savedHeading
                        : DiscoveryMock.resultsHeading(_filter.search),
                    15,
                    FontWeight.w700,
                    AppColors.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                AppText(
                  DiscoveryMock.eventCount(events.length),
                  11,
                  FontWeight.w500,
                  AppColors.textMuted,
                ),
              ],
            ),
            const SizedBox(height: 15),
            for (var i = 0; i < events.length; i++) ...[
              EventTile(
                image: DiscoveryMock.covers[i % 2],
                date: formatEventCardDate(events[i].eventDate),
                title: events[i].title,
                subtitle: DiscoveryMock.tileSubtitle(
                  events[i].clubName,
                  events[i].isFree,
                ),
                onTap: () => _openEvent(events[i]),
              ),
              const SizedBox(height: 13),
            ],
            const SizedBox(height: 12),
            if (saved && events.isEmpty)
              const InfoBanner(
                title: DiscoveryMock.savedEmptyTitle,
                body: DiscoveryMock.savedEmptyBody,
              )
            else
              const InfoBanner(
                title: DiscoveryMock.curiosityBannerTitle,
                body: DiscoveryMock.curiosityBannerBody,
              ),
          ],
        ],
      ),
    );
  }
}
