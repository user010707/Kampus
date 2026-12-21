import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../data/mock/registration_mock.dart';
import '../../data/models/event.dart';
import '../../data/models/registration.dart';
import '../../routes.dart';
import '../../services/api_client.dart';
import '../../services/registrations_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

/// Page 14. Opened with the registration_id as the route argument, and
/// loads `GET /registrations/<registration_id>`.
class TicketScreen extends StatefulWidget {
  const TicketScreen({super.key});

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  Ticket? _ticket;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    final registrationId = ModalRoute.of(context)?.settings.arguments;
    if (registrationId is! int) return;
    try {
      final ticket = await RegistrationsApi.ticket(registrationId);
      if (mounted) setState(() => _ticket = ticket);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticket = _ticket;
    return AppPage(
      title: RegistrationMock.ticketTitle,
      titleX: 57,
      // Material's default text style has a taller line height than the design.
      child: DefaultTextStyle(
        style: const TextStyle(),
        child: ticket == null
            ? const SizedBox.shrink()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 19),
                  _TicketCard(ticket: ticket),
                  const SizedBox(height: 15.8),
                  const AppText(
                    RegistrationMock.ticketNote,
                    12,
                    FontWeight.w400,
                    AppColors.textMuted,
                    lineHeight: 17,
                    align: TextAlign.center,
                  ),
                  const SizedBox(height: 16.2),
                  // Download ticket does nothing yet, as the prompt says.
                  AppButton(RegistrationMock.downloadTicket, onPressed: () {}),
                  const SizedBox(height: 16),
                  AppButton(
                    RegistrationMock.viewEventDetails,
                    style: AppButtonStyle.secondary,
                    onPressed: () => Navigator.pushNamed(
                      context,
                      Routes.event,
                      arguments: ticket.event.eventId,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final event = ticket.event;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        children: [
          Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.successTint,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIcon(
                  'check',
                  size: 14,
                  height: 11,
                  color: AppColors.success,
                ),
                SizedBox(width: 7),
                AppText(
                  RegistrationMock.registered,
                  11,
                  FontWeight.w600,
                  AppColors.success,
                ),
              ],
            ),
          ),
          const SizedBox(height: 11),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AppText(
              event.title,
              24,
              FontWeight.w700,
              AppColors.text,
              lineHeight: 35,
              align: TextAlign.center,
            ),
          ),
          const SizedBox(height: 14),
          AppText(
            formatTicketDate(event.eventDate),
            11,
            FontWeight.w600,
            AppColors.primary,
            align: TextAlign.center,
          ),
          const SizedBox(height: 14.7),
          AppText(
            RegistrationMock.joined([event.location, ticket.university]),
            11,
            FontWeight.w400,
            AppColors.textMuted,
            align: TextAlign.center,
          ),
          const SizedBox(height: 13.7),
          SizedBox(
            height: 230,
            child: Center(
              child: QrImageView(
                key: ValueKey(ticket.qrData),
                data: ticket.qrData,
                size: 174,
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
          const SizedBox(height: 12),
          Container(height: 1, color: AppColors.border),
          const SizedBox(height: 14),
          AppText(ticket.studentName, 17, FontWeight.w600, AppColors.text),
          const SizedBox(height: 15.4),
          if (ticket.studentId != null) ...[
            AppText(
              RegistrationMock.studentId(ticket.studentId!),
              11,
              FontWeight.w400,
              AppColors.textMuted,
            ),
            const SizedBox(height: 14.7),
          ],
          AppText(ticket.ticketCode, 11, FontWeight.w500, AppColors.primary),
          const SizedBox(height: 21.7),
        ],
      ),
    );
  }
}
