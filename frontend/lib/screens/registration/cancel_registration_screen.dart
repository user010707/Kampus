import 'package:material_ui/material_ui.dart';

import '../../data/mock/registration_mock.dart';
import '../../data/models/event.dart';
import '../../data/models/registration.dart';
import '../../routes.dart';
import '../../services/api_client.dart';
import '../../services/registrations_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

/// Page 15. Opened with a [MyEventItem] as the route argument. Yes, cancel
/// registration sends `DELETE /registrations/<registration_id>` and returns
/// to My events, which reloads.
class CancelRegistrationScreen extends StatefulWidget {
  const CancelRegistrationScreen({super.key});

  @override
  State<CancelRegistrationScreen> createState() =>
      _CancelRegistrationScreenState();
}

class _CancelRegistrationScreenState extends State<CancelRegistrationScreen> {
  bool _sending = false;

  Future<void> _cancel(MyEventItem item) async {
    if (_sending) return;
    _sending = true;
    try {
      await RegistrationsApi.cancel(item.registrationId);
      if (mounted) navigateBackTo(context, Routes.myEvents);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      _sending = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = ModalRoute.of(context)?.settings.arguments;
    return AppPage(
      title: RegistrationMock.cancelTitle,
      // Material's default text style has a taller line height than the design.
      child: DefaultTextStyle(
        style: const TextStyle(),
        child: item is! MyEventItem
            ? const SizedBox.shrink()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 23),
                  _card(context, item),
                  const SizedBox(height: 19.8),
                  const AppText(
                    RegistrationMock.cancelFooter,
                    12,
                    FontWeight.w400,
                    AppColors.textMuted,
                    lineHeight: 17,
                    align: TextAlign.center,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _card(BuildContext context, MyEventItem item) {
    final event = item.event;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 3),
              child: AppIcon(
                'ticket_large',
                size: 34,
                height: 25,
                color: AppColors.dangerIcon,
              ),
            ),
          ),
          const SizedBox(height: 27),
          const AppText(
            RegistrationMock.cantMakeIt,
            27,
            FontWeight.w700,
            AppColors.text,
          ),
          const SizedBox(height: 21.4),
          AppText(
            RegistrationMock.cancelQuestion(event.title),
            15,
            FontWeight.w500,
            AppColors.text,
            lineHeight: 22,
          ),
          const SizedBox(height: 18.4),
          const AppText(
            RegistrationMock.cancelBody,
            14,
            FontWeight.w400,
            AppColors.textMuted,
            lineHeight: 20,
          ),
          const SizedBox(height: 18.5),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 15, 14, 15.5),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  formatLongDay(event.eventDate),
                  13,
                  FontWeight.w600,
                  AppColors.text,
                ),
                const SizedBox(height: 8.3),
                AppText(
                  RegistrationMock.joined([
                    formatClockTime(event.eventDate),
                    event.location,
                  ]),
                  12,
                  FontWeight.w400,
                  AppColors.textMuted,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppButton(
            RegistrationMock.keepTicket,
            onPressed: () => Navigator.maybePop(context),
          ),
          const SizedBox(height: 18),
          AppButton(
            RegistrationMock.confirmCancel,
            style: AppButtonStyle.dangerOutline,
            onPressed: () => _cancel(item),
          ),
        ],
      ),
    );
  }
}
