import 'package:material_ui/material_ui.dart';

import '../../data/mock/auth_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'profile_screen.dart';

/// Page 19. Only Log out and the Event reminders switch do something.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _reminders = AuthMock.eventRemindersOn;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: AuthMock.settings,
      bottomBar: const StudentNavBar(index: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 21),
          const AppText(AuthMock.account, 17, FontWeight.w600, AppColors.text),
          const SizedBox(height: 18.43),
          MenuRow(
            icon: 'code',
            iconWidth: 23,
            iconHeight: 20,
            label: AuthMock.personalInformation,
            onTap: () {},
          ),
          const SizedBox(height: 16),
          MenuRow(
            icon: 'ticket',
            iconWidth: 19,
            iconHeight: 15,
            label: AuthMock.universityAndId,
            onTap: () {},
          ),
          const SizedBox(height: 16),
          MenuRow(
            icon: 'settings',
            iconWidth: 21,
            iconHeight: 21,
            label: AuthMock.passwordSecurity,
            onTap: () {},
          ),
          const SizedBox(height: 18),
          const AppText(
            AuthMock.preferences,
            17,
            FontWeight.w600,
            AppColors.text,
          ),
          const SizedBox(height: 18.43),
          AppCard(
            height: 66,
            padding: const EdgeInsets.fromLTRB(14, 15, 14, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        AuthMock.eventReminders,
                        13,
                        FontWeight.w500,
                        AppColors.text,
                      ),
                      SizedBox(height: 6.27),
                      AppText(
                        AuthMock.eventRemindersBody,
                        11,
                        FontWeight.w400,
                        AppColors.textMuted,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: _Toggle(
                    on: _reminders,
                    onTap: () => setState(() => _reminders = !_reminders),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          MenuRow(
            icon: 'bell',
            iconWidth: 18,
            iconHeight: 20,
            label: AuthMock.notificationPreferences,
            onTap: () {},
          ),
          const SizedBox(height: 18),
          const AppText(AuthMock.support, 17, FontWeight.w600, AppColors.text),
          const SizedBox(height: 18.43),
          MenuRow(
            icon: 'heart',
            iconWidth: 21,
            iconHeight: 19,
            label: AuthMock.helpSupport,
            onTap: () {},
          ),
          const SizedBox(height: 16),
          MenuRow(
            icon: 'settings',
            iconWidth: 21,
            iconHeight: 21,
            label: AuthMock.privacyTerms,
            onTap: () {},
          ),
          const SizedBox(height: 16),
          MenuRow(
            icon: 'logout',
            iconWidth: 20,
            iconHeight: 19,
            label: AuthMock.logOut,
            onTap: () => Navigator.pushNamedAndRemoveUntil(
              context,
              '/login',
              (_) => false,
            ),
          ),
          const SizedBox(height: 17),
          const Center(
            child: AppText(
              AuthMock.version,
              11,
              FontWeight.w400,
              AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// 38 x 23 switch with a 17 px white knob. Only the "on" look was designed;
/// "off" uses the border grey with the knob on the left.
class _Toggle extends StatelessWidget {
  const _Toggle({required this.on, required this.onTap});

  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 38,
        height: 23,
        alignment: Alignment.topLeft,
        padding: EdgeInsets.only(left: on ? 18 : 3, top: 4),
        decoration: BoxDecoration(
          color: on ? AppColors.primary : AppColors.border,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Container(
          width: 17,
          height: 17,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}
