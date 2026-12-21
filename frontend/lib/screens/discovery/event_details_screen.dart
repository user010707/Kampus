import 'package:material_ui/material_ui.dart';

import '../../data/mock/clubs_mock.dart';
import '../../data/mock/discovery_mock.dart';
import '../../data/models/event.dart';
import '../../routes.dart';
import '../../services/api_client.dart';
import '../../services/discovery_api.dart';
import '../../services/registrations_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

/// Page 11. Opened with the event_id as the route argument, and loads
/// `GET /events/<event_id>`. Register sends `POST /events/<id>/register`
/// and opens the new ticket; once registered, the button opens the ticket.
class EventDetailsScreen extends StatefulWidget {
  const EventDetailsScreen({super.key});

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  Event? _event;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  int? get _eventId {
    final argument = ModalRoute.of(context)?.settings.arguments;
    return argument is int ? argument : null;
  }

  Future<void> _load() async {
    final eventId = _eventId;
    if (eventId == null) return;
    try {
      final event = await DiscoveryApi.event(eventId);
      if (mounted) setState(() => _event = event);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  Future<void> _openTicket(int registrationId) async {
    await Navigator.pushNamed(
      context,
      Routes.ticket,
      arguments: registrationId,
    );
    // The student may have cancelled from My events in the meantime.
    if (mounted) _load();
  }

  Future<void> _register(Event event) async {
    final registrationId = event.registrationId;
    if (registrationId != null) return _openTicket(registrationId);
    if (_sending) return;
    _sending = true;
    try {
      final newId = await RegistrationsApi.register(event.eventId);
      if (mounted) await _openTicket(newId);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      _sending = false;
    }
  }

  Widget _tag(String text, Color fill, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(20),
    ),
    child: AppText(text, 11, FontWeight.w600, color),
  );

  Widget _infoRow(String icon, String text, FontWeight weight) => Row(
    children: [
      AppIcon(icon, size: 19, color: AppColors.primary),
      const SizedBox(width: 12),
      Expanded(child: AppText(text, 12, weight, AppColors.text)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final event = _event;
    return AppPage(
      title: DiscoveryMock.eventDetailsTitle,
      padding: const EdgeInsets.fromLTRB(25, 12, 25, 24),
      child: event == null ? const SizedBox.shrink() : _details(event),
    );
  }

  Widget _details(Event event) {
    final icon = ClubsMock.iconFor(event.category);
    final description = event.description?.trim() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Event image
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset(
            'assets/images/${DiscoveryMock.covers.first}',
            width: double.infinity,
            height: 205,
            fit: BoxFit.cover,
          ),
        ),

        if (event.category != null || event.isFree) ...[
          const SizedBox(height: 18),
          Wrap(
            spacing: 9,
            children: [
              if (event.category != null)
                _tag(event.category!, AppColors.primaryTint, AppColors.primary),
              if (event.isFree)
                _tag(
                  DiscoveryMock.freeEntry,
                  AppColors.success.withValues(alpha: 0.10),
                  AppColors.success,
                ),
            ],
          ),
        ],

        const SizedBox(height: 14),

        AppText(event.title, 27, FontWeight.w700, AppColors.text),

        const SizedBox(height: 18),

        // Event information
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _infoRow(
                'calendar',
                formatEventSpan(event.eventDate, event.endDate),
                FontWeight.w600,
              ),
              if (event.location != null) ...[
                const SizedBox(height: 14),
                _infoRow('ticket', event.location!, FontWeight.w500),
              ],
            ],
          ),
        ),

        if (description.isNotEmpty) ...[
          const SizedBox(height: 23),
          const AppText(
            DiscoveryMock.aboutHeading,
            18,
            FontWeight.w700,
            AppColors.text,
          ),
          const SizedBox(height: 9),
          AppText(
            description,
            13,
            FontWeight.w400,
            AppColors.textMuted,
            lineHeight: 13 * 1.6,
          ),
        ],

        const SizedBox(height: 20),

        // Club information
        GestureDetector(
          onTap: () => Navigator.pushNamed(
            context,
            Routes.club,
            arguments: event.clubId,
          ),
          child: AppCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: AppIcon(
                      icon.name,
                      size: 21,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        event.clubName,
                        13,
                        FontWeight.w700,
                        AppColors.text,
                      ),
                      const SizedBox(height: 4),
                      AppText(
                        DiscoveryMock.attendance(
                          event.registeredCount,
                          event.spotsLeft,
                        ),
                        11,
                        FontWeight.w400,
                        AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
                const AppIcon(
                  'chevron_right',
                  size: 18,
                  color: AppColors.iconMuted,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 22),

        AppButton(
          event.isRegistered
              ? DiscoveryMock.viewTicket
              : DiscoveryMock.registerLabel(event.isFree),
          onPressed: () => _register(event),
        ),

        const SizedBox(height: 12),

        const Center(
          child: AppText(
            DiscoveryMock.ticketFooter,
            11,
            FontWeight.w400,
            AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
