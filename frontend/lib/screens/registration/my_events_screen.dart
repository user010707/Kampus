
import 'package:material_ui/material_ui.dart';

import '../../core/services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class MyEventsScreen extends StatefulWidget {
  const MyEventsScreen({super.key});

  @override
  State<MyEventsScreen> createState() => _MyEventsScreenState();
}

class _MyEventsScreenState extends State<MyEventsScreen> {
  bool _showPast = false;
  bool _isLoading = true;
  String? _error;

  List<Map<String, dynamic>> _events = [];
  int _eventsAttended = 0;
  int _clubsExplored = 0;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final endpoint = _showPast
          ? '/api/my-events?when=past'
          : '/api/my-events';

      final response = await ApiService.get(endpoint);

      final rawItems = response['items'] as List? ?? [];

      final events = rawItems
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();

      final stats = response['stats'] as Map? ?? {};

      if (!mounted) return;

      setState(() {
        _events = events;
        _eventsAttended =
            (stats['events_attended'] as num?)?.toInt() ?? 0;
        _clubsExplored =
            (stats['clubs_explored'] as num?)?.toInt() ?? 0;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _changeTab(bool showPast) {
    if (_showPast == showPast) return;

    setState(() {
      _showPast = showPast;
    });

    _loadEvents();
  }

  String _formatDate(dynamic value) {
    if (value == null) return 'DATE NOT AVAILABLE';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return 'DATE NOT AVAILABLE';

    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '${months[date.month - 1]} ${date.day} · $hour:$minute $period';
  }

  String _eventStatus(Map<String, dynamic> item) {
    final attended = item['attended'] == true;
    return attended ? 'Attended' : 'Missed';
  }

  Widget _tabs() {
    return Container(
      height: 43,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _tabButton('Upcoming', false),
          _tabButton('Past', true),
        ],
      ),
    );
  }

  Widget _tabButton(String label, bool past) {
    final selected = _showPast == past;

    return Expanded(
      child: GestureDetector(
        onTap: () => _changeTab(past),
        behavior: HitTestBehavior.opaque,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: AppText(
            label,
            12,
            selected ? FontWeight.w600 : FontWeight.w500,
            selected ? AppColors.primaryDark : AppColors.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _eventImage({bool large = false}) {
    return Container(
      width: large ? double.infinity : 76,
      height: large ? 145 : 70,
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: Alignment.center,
      child: AppText(
        'EVENT',
        11,
        FontWeight.w600,
        AppColors.primaryDark,
      ),
    );
  }

  Widget _upcomingCard(Map<String, dynamic> item, bool large) {
    final event = Map<String, dynamic>.from(item['event'] as Map);

    final title = event['title']?.toString() ?? 'Untitled event';
    final location = event['location']?.toString() ?? 'Location unavailable';
    final club = event['club_name']?.toString() ?? 'Unknown club';
    final date = _formatDate(event['event_date']);

    if (!large) {
      return Container(
        height: 94,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            SizedBox(width: 76, child: _eventImage()),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppText(
                    date,
                    10,
                    FontWeight.w600,
                    AppColors.primary,
                  ),
                  const SizedBox(height: 5),
                  AppText(
                    title,
                    14,
                    FontWeight.w600,
                    AppColors.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    'Confirmed · $location',
                    11,
                    FontWeight.w400,
                    AppColors.textMuted,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _eventImage(large: true),
          const SizedBox(height: 13),
          AppText(
            'CONFIRMED  ·  $date',
            10,
            FontWeight.w600,
            AppColors.primaryDark,
          ),
          const SizedBox(height: 10),
          AppText(
            title,
            18,
            FontWeight.w700,
            AppColors.text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 7),
          AppText(
            '$location · $club',
            12,
            FontWeight.w400,
            AppColors.textMuted,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 14),

          // Visual control only. Ticket functionality is outside this task.
          Container(
            height: 48,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const AppText(
              'View QR ticket',
              14,
              FontWeight.w600,
              AppColors.surface,
            ),
          ),

          const SizedBox(height: 10),

          // Visual control only. Cancellation functionality is outside this task.
          const Center(
            child: AppText(
              'Cancel registration',
              12,
              FontWeight.w500,
              AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pastCard(Map<String, dynamic> item) {
    final event = Map<String, dynamic>.from(item['event'] as Map);

    final title = event['title']?.toString() ?? 'Untitled event';
    final club = event['club_name']?.toString() ?? 'Unknown club';
    final date = _formatDate(event['event_date']);
    final status = _eventStatus(item);

    return Container(
      height: 94,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SizedBox(width: 76, child: _eventImage()),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppText(
                  date,
                  10,
                  FontWeight.w600,
                  AppColors.primary,
                ),
                const SizedBox(height: 5),
                AppText(
                  title,
                  14,
                  FontWeight.w600,
                  AppColors.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                AppText(
                  '$status · $club',
                  11,
                  FontWeight.w400,
                  AppColors.textMuted,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _loadingOrError() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 50),
        child: Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
          ),
        ),
      );
    }

    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 35),
        child: Column(
          children: [
            const AppText(
              'Could not load your events.',
              15,
              FontWeight.w600,
              AppColors.text,
            ),
            const SizedBox(height: 8),
            AppText(
              _error!,
              12,
              FontWeight.w400,
              AppColors.textMuted,
              align: TextAlign.center,
            ),
            const SizedBox(height: 15),
            GestureDetector(
              onTap: _loadEvents,
              child: const AppText(
                'Try again',
                13,
                FontWeight.w600,
                AppColors.primary,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _emptyState() {
    return const Padding(
      padding: EdgeInsets.only(top: 45),
      child: Center(
        child: Column(
          children: [
            AppText(
              'No events here yet.',
              16,
              FontWeight.w600,
              AppColors.text,
            ),
            SizedBox(height: 8),
            AppText(
              'Your registered events will appear here.',
              12,
              FontWeight.w400,
              AppColors.textMuted,
              align: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _upcomingContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const InfoBanner(
          title: "You're on the list.",
          body: 'Your registered campus events will appear here.',
          titleSize: 17,
          titleWeight: FontWeight.w600,
          bodySize: 12,
          height: 80,
        ),
        const SizedBox(height: 20),
        if (_isLoading || _error != null)
          _loadingOrError()
        else if (_events.isEmpty)
          _emptyState()
        else
          ..._events.asMap().entries.map(
            (entry) => Padding(
              padding: EdgeInsets.only(
                bottom: entry.key == _events.length - 1 ? 0 : 16,
              ),
              child: _upcomingCard(entry.value, entry.key == 0),
            ),
          ),
      ],
    );
  }

  Widget _pastContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppText(
          'Good times, kept here.',
          23,
          FontWeight.w700,
          AppColors.text,
        ),
        const SizedBox(height: 8),
        const AppText(
          'A look back at the moments you showed up for.',
          13,
          FontWeight.w400,
          AppColors.textMuted,
        ),
        const SizedBox(height: 22),

        if (_isLoading || _error != null)
          _loadingOrError()
        else if (_events.isEmpty)
          _emptyState()
        else
          ..._events.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _pastCard(item),
            ),
          ),

        const SizedBox(height: 14),

        Container(
          height: 99,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      '$_eventsAttended',
                      27,
                      FontWeight.w700,
                      AppColors.primaryDark,
                    ),
                    const SizedBox(height: 5),
                    const AppText(
                      'Events attended',
                      11,
                      FontWeight.w400,
                      AppColors.primaryDark,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      '$_clubsExplored',
                      27,
                      FontWeight.w700,
                      AppColors.primaryDark,
                    ),
                    const SizedBox(height: 5),
                    const AppText(
                      'Clubs explored',
                      11,
                      FontWeight.w400,
                      AppColors.primaryDark,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'My events',
      bottomBar: const StudentNavBar(index: 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _tabs(),
          const SizedBox(height: 20),
          _showPast ? _pastContent() : _upcomingContent(),
        ],
      ),
    );
  }
}
