import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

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
import 'check_in_flow.dart';

TextStyle _ts(double size, FontWeight w, Color c, {double? lineHeight}) =>
    TextStyle(
      fontSize: size,
      fontWeight: w,
      color: c,
      height: lineHeight == null ? 1.2 : lineHeight / size,
    );

const _frameBorder = Color(0xFFA89FF7);

/// Page 26: QR scanner. Checks tickets in for the [Event] passed as the route
/// argument (Open QR scanner on the dashboard), or else the club's next
/// published event. The count bar is `GET /events/<id>/attendance`.
///
/// There is no camera yet: the preview is a picture. Tickets are checked in
/// with "Enter ticket ID manually".
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  Event? _event;
  Attendance? _counts;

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
      final event = argument is Event ? argument : await _nextEvent();
      if (event == null || !mounted) return;
      setState(() => _event = event);
      await _reloadCounts();
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  /// The club's published event that is happening now or comes next.
  Future<Event?> _nextEvent() async {
    final clubId = Session.user.value?.clubId;
    if (clubId == null) return null;
    final events = await EventsApi.clubEvents(clubId, 'published');
    if (events.isEmpty) return null;
    return events.reduce((a, b) => a.eventDate.isBefore(b.eventDate) ? a : b);
  }

  Future<void> _reloadCounts() async {
    final event = _event;
    if (event == null) return;
    try {
      final counts = await DashboardApi.attendance(event.eventId);
      if (mounted) setState(() => _counts = counts);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  Future<void> _enterManually() async {
    final event = _event;
    if (event == null) return;
    final code = await showDialog<String>(
      context: context,
      builder: (context) => const _ManualEntryDialog(),
    );
    if (code == null || !mounted) return;
    await checkInTicket(context, event, code);
    if (mounted) _reloadCounts();
  }

  @override
  Widget build(BuildContext context) {
    final event = _event;
    final counts = _counts;
    return AppPage(
      title: DashboardMock.scanTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          // Event card
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event?.title ?? '',
                  style: _ts(17, FontWeight.w700, AppColors.text),
                ),
                const SizedBox(height: 9),
                Text(
                  event == null
                      ? ''
                      : DashboardMock.eventPlace(
                          event.eventDate,
                          event.location,
                        ),
                  style: _ts(12, FontWeight.w400, AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          // Camera preview: a picture until a camera package is added.
          Container(
            height: 350,
            decoration: BoxDecoration(
              color: AppColors.text,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const SizedBox(height: 36),
                Text(
                  DashboardMock.scanHint,
                  style: _ts(13, FontWeight.w500, AppColors.surface),
                ),
                const SizedBox(height: 22),
                Container(
                  width: 206,
                  height: 206,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _frameBorder, width: 3),
                  ),
                  child: Center(
                    child: QrImageView(
                      data: DashboardMock.previewQr,
                      size: 142,
                      padding: EdgeInsets.zero,
                      backgroundColor: AppColors.surface,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: AppColors.text,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 21),
                Text(
                  DashboardMock.cameraPreview,
                  style: _ts(10, FontWeight.w400, AppColors.surface),
                ),
              ],
            ),
          ),
          const SizedBox(height: 19),
          // Tips
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(width: 1),
              const Padding(
                padding: EdgeInsets.only(top: 5),
                child: AppIcon('scan', size: 22, color: AppColors.primary),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  DashboardMock.scanTips,
                  style: _ts(
                    12,
                    FontWeight.w400,
                    AppColors.textMuted,
                    lineHeight: 17,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          // Count bar
          Container(
            height: 54,
            padding: const EdgeInsets.fromLTRB(16, 0, 17, 0),
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: counts == null
                ? null
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          DashboardMock.checkedInCount(counts.attended),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _ts(
                            15,
                            FontWeight.w600,
                            AppColors.primaryDark,
                          ),
                        ),
                      ),
                      Text(
                        DashboardMock.registeredCount(counts.registered),
                        style: _ts(11, FontWeight.w500, AppColors.primaryDark),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 18),
          AppButton(
            DashboardMock.enterManually,
            style: AppButtonStyle.secondary,
            onPressed: _enterManually,
          ),
          const SizedBox(height: 19),
          // Flashlight: tapping does nothing (there is no camera yet).
          Center(
            child: Text(
              DashboardMock.flashlight,
              style: _ts(11, FontWeight.w400, AppColors.textMuted),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

/// Asks for a ticket code. Returns it, or null when cancelled.
class _ManualEntryDialog extends StatefulWidget {
  const _ManualEntryDialog();

  @override
  State<_ManualEntryDialog> createState() => _ManualEntryDialogState();
}

class _ManualEntryDialogState extends State<_ManualEntryDialog> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _submit() {
    if (_code.text.trim().isEmpty) return;
    Navigator.pop(context, _code.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: const AppText(
        DashboardMock.manualTitle,
        17,
        FontWeight.w700,
        AppColors.text,
      ),
      content: AppTextField(
        label: DashboardMock.manualLabel,
        hint: DashboardMock.manualHint,
        controller: _code,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const AppText(
            DashboardMock.manualCancel,
            13,
            FontWeight.w600,
            AppColors.textMuted,
          ),
        ),
        TextButton(
          onPressed: _submit,
          child: const AppText(
            DashboardMock.manualCheckIn,
            13,
            FontWeight.w600,
            AppColors.primary,
          ),
        ),
      ],
    );
  }
}
