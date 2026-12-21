import 'package:material_ui/material_ui.dart';

import '../../data/mock/dashboard_mock.dart';
import '../../data/models/check_in.dart';
import '../../data/models/event.dart';
import '../../routes.dart';
import '../../services/api_client.dart';
import '../../services/check_in_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

/// Sends [ticketCode] to `POST /check-in` for [event] and opens the page for
/// the answer: success (27), invalid (28) or already used (29). Completes
/// when that page is closed.
Future<void> checkInTicket(
  BuildContext context,
  Event event,
  String ticketCode,
) async {
  if (ticketCode.trim().isEmpty) return;
  try {
    final result = await CheckInApi.checkIn(event.eventId, ticketCode);
    if (!context.mounted) return;
    final route = switch (result.result) {
      'checked_in' => Routes.checkInSuccess,
      'already_checked_in' => Routes.checkInUsed,
      _ => Routes.checkInInvalid,
    };
    await Navigator.pushNamed(
      context,
      route,
      arguments: CheckInOutcome(event, result),
    );
  } on ApiException catch (e) {
    if (context.mounted) showMessage(context, e.message);
  }
}

/// The result pages' argument, or null when opened without one.
CheckInOutcome? outcomeOf(BuildContext context) {
  final argument = ModalRoute.of(context)?.settings.arguments;
  return argument is CheckInOutcome ? argument : null;
}

/// The grey box with the student, ticket and event on pages 27 and 29.
class CheckInDetailsBox extends StatelessWidget {
  const CheckInDetailsBox({
    super.key,
    required this.outcome,
    required this.lastLine,
    required this.lastColor,
  });

  final CheckInOutcome outcome;
  final String lastLine;
  final Color lastColor;

  @override
  Widget build(BuildContext context) {
    final result = outcome.result;
    return Container(
      width: double.infinity,
      // A minimum, so a long name or event title grows the box.
      constraints: const BoxConstraints(minHeight: 168),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            result.studentName ?? '',
            18,
            FontWeight.w600,
            AppColors.text,
          ),
          if (result.studentId != null) ...[
            const SizedBox(height: 13),
            AppText(
              DashboardMock.studentIdLine(result.studentId!),
              12,
              FontWeight.w400,
              AppColors.textMuted,
            ),
          ],
          const SizedBox(height: 13),
          AppText(
            DashboardMock.ticketLine(result.ticketCode ?? ''),
            12,
            FontWeight.w400,
            AppColors.textMuted,
          ),
          const SizedBox(height: 13),
          AppText(outcome.event.title, 13, FontWeight.w600, AppColors.text),
          const SizedBox(height: 13),
          AppText(lastLine, 12, FontWeight.w400, lastColor),
        ],
      ),
    );
  }
}
