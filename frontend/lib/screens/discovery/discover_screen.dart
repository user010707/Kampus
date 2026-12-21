import 'package:material_ui/material_ui.dart';

import '../../data/mock/discovery_mock.dart';
import '../../data/models/event.dart';
import '../../routes.dart';
import '../../services/api_client.dart';
import '../../services/discovery_api.dart';
import '../../services/events_api.dart';
import '../../services/profile_api.dart';
import '../../services/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

/// Page 8. The chips are "For you" and the categories from `GET /categories`.
/// The first event of `GET /events` is the spotlight, the next ones are
/// "Coming up for you".
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  int _selectedCategory = 0;
  List<String> _categories = const [];
  String _university = '';
  List<Event> _events = const [];

  // Counts loads, so an answer for a chip that is no longer selected is
  // ignored.
  int _load = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadHeader();
      _reload();
    });
  }

  Future<void> _loadHeader() async {
    try {
      final results = await Future.wait([
        EventsApi.categories(),
        ProfileApi.profile().then((p) => p.universityName),
      ]);
      if (!mounted) return;
      setState(() {
        _categories = results[0] as List<String>;
        _university = (results[1] as String).toUpperCase();
      });
    } on ApiException {
      // The events' own load shows the error.
    }
  }

  Future<void> _reload() async {
    final load = ++_load;
    final category = _selectedCategory == 0
        ? null
        : _categories[_selectedCategory - 1];
    try {
      final events = await DiscoveryApi.events(
        EventFilter(category: category),
        limit: DiscoveryMock.discoverCount,
      );
      if (mounted && load == _load) setState(() => _events = events);
    } on ApiException catch (e) {
      if (mounted && load == _load) showMessage(context, e.message);
    }
  }

  void _selectCategory(int index) {
    if (index == _selectedCategory) return;
    setState(() => _selectedCategory = index);
    _reload();
  }

  Future<void> _openSearch() async {
    await Navigator.pushNamed(context, Routes.search);
    if (mounted) _reload();
  }

  Future<void> _openEvent(Event event) async {
    await Navigator.pushNamed(context, Routes.event, arguments: event.eventId);
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final chips = [DiscoveryMock.forYou, ..._categories];
    final spotlight = _events.isEmpty ? null : _events.first;
    final comingUp = _events.skip(1).toList();
    return AppPage(
      showBack: false,
      padding: const EdgeInsets.fromLTRB(25, 12, 25, 24),
      bottomBar: const StudentNavBar(index: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  _university,
                  10,
                  FontWeight.w700,
                  AppColors.primary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const AppIcon('bell', size: 19, color: AppColors.textMuted),
            ],
          ),
          const SizedBox(height: 17),
          ValueListenableBuilder(
            valueListenable: Session.user,
            builder: (context, user, _) => AppText(
              DiscoveryMock.greeting(user?.fullName ?? ''),
              23,
              FontWeight.w700,
              AppColors.text,
            ),
          ),
          const SizedBox(height: 18),
          AppSearchField(hint: DiscoveryMock.searchHint, onTap: _openSearch),
          const SizedBox(height: 16),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: [
              for (var i = 0; i < chips.length; i++)
                AppChip(
                  chips[i],
                  selected: _selectedCategory == i,
                  onTap: () => _selectCategory(i),
                ),
            ],
          ),
          if (spotlight != null) ...[
            const SizedBox(height: 27),
            SectionHeader(
              DiscoveryMock.spotlightTitle,
              action: DiscoveryMock.seeAll,
              onAction: _openSearch,
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () => _openEvent(spotlight),
              child: AppCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Image.asset(
                        'assets/images/${DiscoveryMock.covers.first}',
                        width: double.infinity,
                        height: 165,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 13),
                    AppText(
                      formatTicketDate(spotlight.eventDate),
                      10,
                      FontWeight.w600,
                      AppColors.primary,
                    ),
                    const SizedBox(height: 7),
                    AppText(
                      spotlight.title,
                      17,
                      FontWeight.w700,
                      AppColors.text,
                    ),
                    const SizedBox(height: 6),
                    AppText(
                      DiscoveryMock.spotlightSubtitle(
                        spotlight.location,
                        spotlight.isFree,
                      ),
                      11,
                      FontWeight.w400,
                      AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (comingUp.isNotEmpty) ...[
            const SizedBox(height: 25),
            SectionHeader(
              DiscoveryMock.comingUpTitle,
              action: DiscoveryMock.viewAll,
              onAction: _openSearch,
            ),
            for (var i = 0; i < comingUp.length; i++) ...[
              const SizedBox(height: 13),
              EventTile(
                image: DiscoveryMock.covers[(i + 1) % 2],
                date: formatTicketDate(comingUp[i].eventDate),
                title: comingUp[i].title,
                subtitle: DiscoveryMock.tileSubtitle(
                  comingUp[i].clubName,
                  comingUp[i].isFree,
                ),
                onTap: () => _openEvent(comingUp[i]),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
