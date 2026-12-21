import 'package:material_ui/material_ui.dart';

import '../../data/mock/clubs_mock.dart';
import '../../data/models/event.dart';
import '../../services/api_client.dart';
import '../../services/events_api.dart';
import '../../services/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

/// Page 24. The Events tab on the representative side. Each tab loads
/// `GET /clubs/<club_id>/events?status=...`. The list reloads after coming
/// back from Create, Edit or Delete.
class ManageEventsScreen extends StatefulWidget {
  const ManageEventsScreen({super.key});

  @override
  State<ManageEventsScreen> createState() => _ManageEventsScreenState();
}

class _ManageEventsScreenState extends State<ManageEventsScreen> {
  int _tab = 0;
  List<Event> _events = const [];

  // Counts loads, so an answer for a tab that is no longer shown is ignored.
  int _load = 0;

  @override
  void initState() {
    super.initState();
    // After the first frame, so a message can be shown if there is no club.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reload();
    });
  }

  Future<void> _reload() async {
    final clubId = Session.user.value?.clubId;
    if (clubId == null) {
      showMessage(context, ClubsMock.noClub);
      return;
    }
    final load = ++_load;
    final tab = ClubsMock.manageTabStatuses[_tab];
    try {
      final events = await EventsApi.clubEvents(clubId, tab);
      if (mounted && load == _load) setState(() => _events = events);
    } on ApiException catch (e) {
      if (mounted && load == _load) showMessage(context, e.message);
    }
  }

  void _selectTab(int index) {
    if (index == _tab) return;
    setState(() {
      _tab = index;
      // No loading state was designed, so the old tab's cards go away first.
      _events = const [];
    });
    _reload();
  }

  Future<void> _open(String route, [Event? event]) async {
    await Navigator.pushNamed(context, route, arguments: event);
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: ClubsMock.manageTitle,
      titleX: 57,
      bottomBar: const ClubNavBar(index: 1),
      // Material's default text style has a taller line height than the design.
      // An empty style lets Inter use its own.
      child: DefaultTextStyle(
        style: const TextStyle(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 19),
            AppButton(
              ClubsMock.createEvent,
              onPressed: () => _open('/club/events/create'),
            ),
            const SizedBox(height: 16),
            AppSegmented(
              labels: ClubsMock.manageTabs,
              index: _tab,
              onChanged: _selectTab,
              height: 40,
              pillRadius: 12,
              fontSize: 11,
              unselectedWeight: FontWeight.w600,
            ),
            for (var i = 0; i < _events.length; i++) ...[
              const SizedBox(height: 16),
              _ManagedEventCard(
                event: _events[i],
                cover: ClubsMock.eventCovers[i % ClubsMock.eventCovers.length],
                onEdit: () => _open('/club/events/edit', _events[i]),
                onStudents: () => _open('/club/students', _events[i]),
                onDelete: () => _open('/club/events/delete', _events[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ManagedEventCard extends StatelessWidget {
  const _ManagedEventCard({
    required this.event,
    required this.cover,
    required this.onEdit,
    required this.onStudents,
    required this.onDelete,
  });

  final Event event;
  final String cover;
  final VoidCallback onEdit;
  final VoidCallback onStudents;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/images/$cover',
              height: 95,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                height: 25,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  widthFactor: 1,
                  child: AppText(
                    ClubsMock.statusBadges[event.status] ?? event.status,
                    10,
                    FontWeight.w600,
                    AppColors.primaryDark,
                  ),
                ),
              ),
              const Spacer(),
              AppText(
                formatEventCardDate(event.eventDate),
                10,
                FontWeight.w500,
                AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 11),
          AppText(event.title, 16, FontWeight.w700, AppColors.text),
          const SizedBox(height: 13.6),
          AppText(
            ClubsMock.registered(event.registeredCount, event.capacity),
            12,
            FontWeight.w400,
            AppColors.textMuted,
          ),
          const SizedBox(height: 11.5),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  ClubsMock.editEvent,
                  style: AppButtonStyle.secondary,
                  onPressed: onEdit,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  ClubsMock.students,
                  style: AppButtonStyle.secondary,
                  onPressed: onStudents,
                ),
              ),
              const SizedBox(width: 19),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onDelete,
                child: const AppIcon(
                  'trash',
                  size: 18,
                  height: 18,
                  color: AppColors.dangerIcon,
                ),
              ),
              const SizedBox(width: 10),
            ],
          ),
        ],
      ),
    );
  }
}
