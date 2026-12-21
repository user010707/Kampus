import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/mock/clubs_mock.dart';
import '../../data/models/event.dart';
import '../../services/api_client.dart';
import '../../services/events_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

/// Page 25. Opened with the [Event] as the route's arguments, from the trash
/// icon on Manage events. Delete event sends `DELETE /events/<id>`, which
/// cancels the event and its tickets.
class DeleteEventScreen extends StatefulWidget {
  const DeleteEventScreen({super.key});

  @override
  State<DeleteEventScreen> createState() => _DeleteEventScreenState();
}

class _DeleteEventScreenState extends State<DeleteEventScreen> {
  late final TapGestureRecognizer _editLink = TapGestureRecognizer()
    ..onTap = _openEdit;
  bool _deleting = false;

  Event? get _event => ModalRoute.of(context)?.settings.arguments as Event?;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Nothing to delete when opened without an event.
    if (_event == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.maybePop(context);
      });
    }
  }

  @override
  void dispose() {
    _editLink.dispose();
    super.dispose();
  }

  /// "Edit your event". After saving there, go back to Manage events too, so
  /// its list shows the change.
  Future<void> _openEdit() async {
    final saved = await Navigator.pushNamed(
      context,
      '/club/events/edit',
      arguments: _event,
    );
    if (saved == true && mounted) Navigator.pop(context, true);
  }

  Future<void> _delete(Event event) async {
    if (_deleting) return;
    setState(() => _deleting = true);
    try {
      final message = await EventsApi.delete(event.eventId);
      if (!mounted) return;
      showMessage(context, message, error: false);
      navigateBackTo(context, '/club/events');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _deleting = false);
      showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = _event;
    if (event == null) return const AppPage(child: SizedBox.shrink());
    return AppPage(
      title: ClubsMock.deleteTitle,
      titleColor: AppColors.danger,
      titleX: 57,
      // Material's default text style has a taller line height than the design.
      // An empty style lets Inter use its own.
      child: DefaultTextStyle(
        style: const TextStyle(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 23),
            AppCard(
              height: 505,
              padding: const EdgeInsets.fromLTRB(24, 27, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(left: 3),
                      child: AppIcon(
                        'trash_large',
                        size: 34,
                        height: 34,
                        color: AppColors.dangerIcon,
                      ),
                    ),
                  ),
                  const SizedBox(height: 23),
                  const AppText(
                    ClubsMock.deleteHeading,
                    27,
                    FontWeight.w700,
                    AppColors.text,
                  ),
                  const SizedBox(height: 24.3),
                  AppText(event.title, 17, FontWeight.w600, AppColors.text),
                  const SizedBox(height: 19.9),
                  AppText(
                    ClubsMock.deleteBody(event.registeredCount),
                    14,
                    FontWeight.w400,
                    AppColors.textMuted,
                    lineHeight: 20,
                  ),
                  const SizedBox(height: 18.5),
                  const InfoBanner(
                    title: ClubsMock.deleteWarningTitle,
                    body: ClubsMock.deleteWarningBody,
                    tone: BannerTone.red,
                    titleSize: 13,
                    gap: 8,
                    padding: EdgeInsets.fromLTRB(14, 15, 14, 0),
                    height: 87,
                  ),
                  const SizedBox(height: 18),
                  AppButton(
                    ClubsMock.keepEvent,
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  const SizedBox(height: 18),
                  AppButton(
                    ClubsMock.deleteEvent,
                    style: AppButtonStyle.dangerOutline,
                    onPressed: () => _delete(event),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 19.8),
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: ClubsMock.deleteFooterStart),
                  TextSpan(
                    text: ClubsMock.deleteFooterLink,
                    recognizer: _editLink,
                  ),
                  const TextSpan(text: ClubsMock.deleteFooterEnd),
                ],
              ),
              textAlign: TextAlign.center,
              style: appText(
                12,
                FontWeight.w400,
                AppColors.textMuted,
                lineHeight: 17,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
