import 'package:material_ui/material_ui.dart';

import '../../data/mock/dashboard_mock.dart';
import '../../data/models/dashboard.dart';
import '../../data/models/event.dart';
import '../../routes.dart';
import '../../services/api_client.dart';
import '../../services/clubs_api.dart';
import '../../services/dashboard_api.dart';
import '../../services/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

TextStyle _ts(double size, FontWeight w, Color c) =>
    TextStyle(fontSize: size, fontWeight: w, color: c, height: 1.2);

/// Page 20: club dashboard (Overview tab). Loads
/// `GET /clubs/<club_id>/dashboard` and the club's name.
class ClubDashboardScreen extends StatefulWidget {
  const ClubDashboardScreen({super.key});

  @override
  State<ClubDashboardScreen> createState() => _ClubDashboardScreenState();
}

class _ClubDashboardScreenState extends State<ClubDashboardScreen> {
  int _period = 0;
  String _clubName = '';
  Dashboard? _data;

  // Counts loads, so an answer for a period that is no longer shown is ignored.
  int _load = 0;

  int? get _clubId => Session.user.value?.clubId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadClubName();
      _reload();
    });
  }

  Future<void> _loadClubName() async {
    final clubId = _clubId;
    if (clubId == null) return;
    try {
      final club = await ClubsApi.club(clubId);
      if (mounted) setState(() => _clubName = club.name);
    } on ApiException {
      // The dashboard's own load shows the error.
    }
  }

  Future<void> _reload() async {
    final clubId = _clubId;
    if (clubId == null) return;
    final load = ++_load;
    try {
      final data = await DashboardApi.dashboard(
        clubId,
        DashboardMock.periodValues[_period],
      );
      if (mounted && load == _load) setState(() => _data = data);
    } on ApiException catch (e) {
      if (mounted && load == _load) showMessage(context, e.message);
    }
  }

  void _switchPeriod() {
    setState(() => _period = 1 - _period);
    _reload();
  }

  Future<void> _open(String route, [Object? argument]) async {
    await Navigator.of(context).pushNamed(route, arguments: argument);
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: const ClubNavBar(index: 0),
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 393),
            child: SingleChildScrollView(
              // 14 = 58 (label y) - 44 (status bar drawn by the phone)
              padding: const EdgeInsets.fromLTRB(25, 14, 25, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(),
                  const SizedBox(height: 19),
                  _periodRow(),
                  if (data != null) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            label: DashboardMock.registrationsLabel,
                            value: DashboardMock.count(data.registrations),
                            change: DashboardMock.registrationsChange(
                              data.registrationsChangePercent,
                              _period,
                            ),
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: StatCard(
                            label: DashboardMock.attendanceRateLabel,
                            value: DashboardMock.wholePercent(
                              data.attendanceRate,
                            ),
                            change: DashboardMock.attendanceChange(
                              data.attendanceChangePoints,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            label: DashboardMock.eventsHostedLabel,
                            value: DashboardMock.count(data.eventsHosted),
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: StatCard(
                            label: DashboardMock.followersLabel,
                            value: DashboardMock.count(data.followers),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _weekCard(data),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DashboardMock.nextTitle,
                          style: _ts(17, FontWeight.w600, AppColors.text),
                        ),
                        GestureDetector(
                          onTap: () => _open(Routes.manageEvents),
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              DashboardMock.manage,
                              style: _ts(
                                11,
                                FontWeight.w600,
                                AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (data.nextEvent != null) ...[
                      const SizedBox(height: 19),
                      _nextEventCard(data.nextEvent!),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DashboardMock.workspaceLabel,
                style: _ts(10, FontWeight.w600, AppColors.primary),
              ),
              const SizedBox(height: 7),
              Text(_clubName, style: _ts(23, FontWeight.w700, AppColors.text)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 11),
          child: AppIcon('code_large', size: 31, color: AppColors.primary),
        ),
      ],
    );
  }

  // "This semester" row. No open state was designed, so a tap switches
  // between this semester and this month.
  Widget _periodRow() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _switchPeriod,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.primaryTint,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),
            AppIcon('calendar', size: 16, color: AppColors.primaryDark),
            const SizedBox(width: 9),
            Text(
              DashboardMock.periods[_period],
              style: _ts(12, FontWeight.w500, AppColors.primaryDark),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: AppIcon(
                'chevron_down',
                size: 9,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(width: 11),
          ],
        ),
      ),
    );
  }

  Widget _weekCard(Dashboard data) {
    final week = data.weekRegistrations;
    final most = week.fold(0, (a, b) => b > a ? b : a);
    // The busiest day is the purple bar.
    final highlight = most == 0 ? -1 : week.indexOf(most);
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(17, 19, 18, 19),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    DashboardMock.weekTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _ts(17, FontWeight.w600, AppColors.text),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    DashboardMock.weekChange(data.registrationsChangePercent),
                    style: _ts(11, FontWeight.w600, AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 5, 0),
              child: Column(
                children: [
                  SizedBox(
                    height: 86,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < week.length; i++)
                          Container(
                            width: 22,
                            height: most == 0
                                ? 0
                                : week[i] * DashboardMock.weekBarMax / most,
                            decoration: BoxDecoration(
                              color: i == highlight
                                  ? AppColors.primary
                                  : AppColors.barTint,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final d in DashboardMock.weekDays)
                        SizedBox(
                          width: 22,
                          child: Center(
                            child: Text(
                              d,
                              style: _ts(
                                10,
                                FontWeight.w500,
                                AppColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nextEventCard(Event event) {
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(14, 15, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(event.title, style: _ts(15, FontWeight.w600, AppColors.text)),
            const SizedBox(height: 11),
            Text(
              DashboardMock.nextEventInfo(
                formatEventCardDate(event.eventDate).split(' · ').first,
                event.registeredCount,
                event.capacity,
              ),
              style: _ts(11, FontWeight.w400, AppColors.textMuted),
            ),
            const SizedBox(height: 9),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                DashboardMock.openScanner,
                onPressed: () => _open(Routes.scanner, event),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
