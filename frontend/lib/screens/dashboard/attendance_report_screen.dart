import 'package:material_ui/material_ui.dart';

import '../../data/mock/dashboard_mock.dart';
import '../../data/models/dashboard.dart';
import '../../data/models/event.dart';
import '../../services/api_client.dart';
import '../../services/dashboard_api.dart';
import '../../services/events_api.dart';
import '../../services/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

TextStyle _ts(double size, FontWeight w, Color c, {double? lineHeight}) =>
    TextStyle(
      fontSize: size,
      fontWeight: w,
      color: c,
      height: lineHeight == null ? 1.2 : lineHeight / size,
    );

/// Page 30: attendance report (Reports tab). Shows the [Event] passed as the
/// route argument, or else the club's latest event that has started, with
/// `GET /events/<event_id>/attendance`.
/// The event row lists the club's started events to pick another one.
/// Export does nothing.
class AttendanceReportScreen extends StatefulWidget {
  const AttendanceReportScreen({super.key});

  @override
  State<AttendanceReportScreen> createState() => _AttendanceReportScreenState();
}

class _AttendanceReportScreenState extends State<AttendanceReportScreen> {
  Event? _event;
  Attendance? _data;
  List<Event> _started = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    try {
      final argument = ModalRoute.of(context)?.settings.arguments;
      final started = await _startedEvents();
      if (mounted) setState(() => _started = started);
      final event = argument is Event
          ? argument
          : (started.isEmpty ? null : started.first);
      if (event != null) await _show(event);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  Future<void> _show(Event event) async {
    final data = await DashboardApi.attendance(event.eventId);
    if (mounted) {
      setState(() {
        _event = event;
        _data = data;
      });
    }
  }

  /// The event row: a sheet with the started events, newest first.
  Future<void> _pickEvent() async {
    if (_started.length < 2) return;
    final picked = await showModalBottomSheet<Event>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            for (final e in _started)
              ListTile(
                title: Text(
                  e.title,
                  style: _ts(14, FontWeight.w600, AppColors.text),
                ),
                subtitle: Text(
                  formatEventDay(e.eventDate),
                  style: _ts(11, FontWeight.w400, AppColors.textMuted),
                ),
                trailing: e.eventId == _event?.eventId
                    ? const AppIcon('check', size: 14, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.pop(context, e),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted || picked.eventId == _event?.eventId) {
      return;
    }
    try {
      await _show(picked);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  /// The ended events and the published ones (which include any event
  /// happening now) that have started, latest first.
  Future<List<Event>> _startedEvents() async {
    final clubId = Session.user.value?.clubId;
    if (clubId == null) return const [];
    final now = DateTime.now();
    final events =
        [
            ...await EventsApi.clubEvents(clubId, 'past'),
            ...await EventsApi.clubEvents(clubId, 'published'),
          ].where((e) => !e.eventDate.isAfter(now)).toList()
          ..sort((a, b) => b.eventDate.compareTo(a.eventDate));
    return events;
  }

  @override
  Widget build(BuildContext context) {
    final event = _event;
    final data = _data;
    return AppPage(
      title: DashboardMock.reportTitle,
      bottomBar: const ClubNavBar(index: 2),
      child: event == null || data == null
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 18),
                // Event picker row
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _pickEvent,
                  child: AppCard(
                    padding: const EdgeInsets.fromLTRB(14, 15, 15, 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event.title,
                                style: _ts(14, FontWeight.w600, AppColors.text),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                [
                                  formatEventDay(event.eventDate),
                                  ?event.location,
                                ].join(' · '),
                                style: _ts(
                                  11,
                                  FontWeight.w400,
                                  AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 18),
                          child: AppIcon(
                            'chevron_down',
                            size: 9,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: DashboardMock.registeredLabel,
                        value: DashboardMock.count(data.registered),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: StatCard(
                        label: DashboardMock.attendedLabel,
                        value: DashboardMock.count(data.attended),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: DashboardMock.absentLabel,
                        value: DashboardMock.count(data.absent),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: StatCard(
                        label: DashboardMock.attendanceRateLabel,
                        value: DashboardMock.exactPercent(data.attendanceRate),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Chart card
                AppCard(
                  padding: const EdgeInsets.fromLTRB(17, 19, 24, 19),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DashboardMock.roomTitle,
                        style: _ts(17, FontWeight.w600, AppColors.text),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        DashboardMock.roomSub(data.attended, data.registered),
                        style: _ts(11, FontWeight.w400, AppColors.textMuted),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 18,
                        child: Row(
                          children: [
                            // Nobody registered: the bar is all grey.
                            if (data.attended > 0)
                              Expanded(
                                flex: data.attended,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            if (data.absent > 0 || data.registered == 0)
                              Expanded(
                                flex: data.registered == 0 ? 1 : data.absent,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.border,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          SizedBox(
                            width: 160,
                            child: Text(
                              DashboardMock.legendAttended(data.attended),
                              style: _ts(
                                11,
                                FontWeight.w500,
                                AppColors.primaryDark,
                              ),
                            ),
                          ),
                          Text(
                            DashboardMock.legendAbsent(data.absent),
                            style: _ts(
                              11,
                              FontWeight.w500,
                              AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Turnout banner (title is 15 px here, drawn privately)
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 17, 16, 15),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DashboardMock.turnoutTitle(data.attendanceRate),
                        style: _ts(15, FontWeight.w600, AppColors.primaryDark),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        DashboardMock.turnoutBody(
                          data.attendanceRate,
                          data.mostCheckedInBy == null
                              ? null
                              : formatClockTime(data.mostCheckedInBy!),
                        ),
                        style: _ts(
                          12,
                          FontWeight.w400,
                          AppColors.primaryDark,
                          lineHeight: 17,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(DashboardMock.exportReport, onPressed: () {}),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}
