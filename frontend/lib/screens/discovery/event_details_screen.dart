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
  bool _saving = false;
  bool _saved = false;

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
      if (mounted) {
        setState(() {
          _event = event;
          _saved = event.isSaved;
        });
      }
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

  /// The heart in the header: `POST` or `DELETE /events/<id>/save`.
  Future<void> _toggleSaved(Event event) async {
    if (_saving) return;
    _saving = true;
    try {
      final saved = await DiscoveryApi.save(event.eventId, saved: !_saved);
      if (mounted) setState(() => _saved = saved);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      _saving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = _event;
    return AppPage(
      title: DiscoveryMock.eventDetailsTitle,
      trailing: event == null
          ? null
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _toggleSaved(event),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: _saved
                    ? const Icon(
                        Icons.favorite,
                        size: 15,
                        color: AppColors.primary,
                      )
                    : const AppIcon(
                        'heart_small',
                        size: 15,
                        color: AppColors.primary,
                      ),
              ),
            ),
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
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset(
            'assets/images/${DiscoveryMock.covers.first}',
            width: double.infinity,
            height: 175,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 16),
        // As drawn: the category is a selected chip, the price a plain one.
        Wrap(
          spacing: 9,
          children: [
            if (event.category != null)
              AppChip(event.category!, selected: true, onTap: () {}),
            AppChip(
              event.isFree ? DiscoveryMock.freeEntry : DiscoveryMock.paidEntry,
              selected: false,
              onTap: () {},
            ),
          ],
        ),
        const SizedBox(height: 18),
        AppText(
          event.title,
          27,
          FontWeight.w700,
          AppColors.text,
          lineHeight: 35,
        ),
        const SizedBox(height: 20),
        AppCard(
          padding: const EdgeInsets.fromLTRB(17, 14, 14, 14),
          child: Row(
            children: [
              const AppIcon('calendar', size: 17, color: AppColors.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      formatEventSpan(event.eventDate, event.endDate),
                      12.5,
                      FontWeight.w600,
                      AppColors.text,
                    ),
                    if (event.location != null) ...[
                      const SizedBox(height: 5),
                      AppText(
                        event.location!,
                        11,
                        FontWeight.w400,
                        AppColors.textMuted,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (description.isNotEmpty) ...[
          const SizedBox(height: 22),
          const AppText(
            DiscoveryMock.aboutHeading,
            17,
            FontWeight.w600,
            AppColors.text,
          ),
          const SizedBox(height: 12),
          AppText(
            description,
            13,
            FontWeight.w400,
            AppColors.textMuted,
            lineHeight: 20,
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
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(14),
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
                        14,
                        FontWeight.w600,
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
                  size: 9,
                  height: 13,
                  color: AppColors.iconMuted,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 17),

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
