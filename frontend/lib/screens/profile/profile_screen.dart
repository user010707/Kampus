import 'package:material_ui/material_ui.dart';

import '../../data/mock/auth_mock.dart';
import '../../data/models/user.dart';
import '../../services/api_client.dart';
import '../../services/profile_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

/// The 49 px white row with a purple icon, a label, an optional grey value
/// and a chevron. Used on Profile and Settings.
class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.icon,
    required this.iconWidth,
    required this.iconHeight,
    required this.label,
    this.value,
    this.onTap,
  });

  final String icon;
  final double iconWidth;
  final double iconHeight;
  final String label;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 49,
        padding: const EdgeInsets.only(left: 13, right: 17),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 23,
              child: Center(
                child: AppIcon(
                  icon,
                  size: iconWidth,
                  height: iconHeight,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: AppText(
                label,
                13,
                FontWeight.w500,
                AppColors.text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (value != null) ...[
              AppText(value!, 11, FontWeight.w400, AppColors.textMuted),
              const SizedBox(width: 16),
            ],
            const AppIcon(
              'chevron_right',
              size: 9,
              height: 13,
              color: AppColors.iconMuted,
            ),
          ],
        ),
      ),
    );
  }
}

/// Page 18. The Profile tab, filled from `GET /profile`.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Profile? _profile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final profile = await ProfileApi.profile();
      if (mounted) setState(() => _profile = profile);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  static String _count(int n, String one, String many) =>
      '$n ${n == 1 ? one : many}';

  @override
  Widget build(BuildContext context) {
    final p = _profile;
    // Until the answer arrives the page keeps its shape with empty values.
    final roleLabel = p == null
        ? ''
        : p.role == 'student'
        ? AuthMock.roleStudent
        : AuthMock.roleClub;
    return AppPage(
      title: AuthMock.profileTitle,
      trailing: AppHeaderAction(
        AuthMock.edit,
        onTap: () async {
          final saved = await Navigator.pushNamed(context, '/profile/edit');
          if (saved == true) _load();
        },
      ),
      bottomBar: const StudentNavBar(index: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 21),
          AppCard(
            height: 170,
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  p?.fullName ?? '',
                  27,
                  FontWeight.w700,
                  AppColors.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 11.33),
                AppText(
                  p?.email ?? '',
                  12,
                  FontWeight.w400,
                  AppColors.textMuted,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8.48),
                AppText(
                  p?.universityName ?? '',
                  12,
                  FontWeight.w400,
                  AppColors.textMuted,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 7.48),
                if (p != null)
                  Container(
                    height: 35,
                    padding: const EdgeInsets.symmetric(horizontal: 9),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: AppText(
                        roleLabel,
                        12,
                        FontWeight.w500,
                        AppColors.surface,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppCard(
            height: 90,
            color: AppColors.primaryTint,
            padding: const EdgeInsets.fromLTRB(18, 20, 0, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 106,
                  child: _Stat(
                    '${p?.attendedCount ?? ''}',
                    AuthMock.attendedLabel,
                  ),
                ),
                Expanded(
                  flex: 107,
                  child: _Stat(
                    '${p?.upcomingCount ?? ''}',
                    AuthMock.upcomingLabel,
                  ),
                ),
                Expanded(
                  flex: 112,
                  child: _Stat(
                    '${p?.followingCount ?? ''}',
                    AuthMock.followingLabel,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const AppText(
            AuthMock.essentials,
            17,
            FontWeight.w600,
            AppColors.text,
          ),
          const SizedBox(height: 20.43),
          MenuRow(
            icon: 'ticket',
            iconWidth: 19,
            iconHeight: 15,
            label: AuthMock.myEvents,
            value: p == null
                ? null
                : _count(p.upcomingCount, 'upcoming', 'upcoming'),
            onTap: () => Navigator.pushReplacementNamed(context, '/my-events'),
          ),
          const SizedBox(height: 18),
          MenuRow(
            icon: 'heart',
            iconWidth: 21,
            iconHeight: 19,
            label: AuthMock.savedEvents,
            value: p == null ? null : _count(p.savedCount, 'saved', 'saved'),
            onTap: () async {
              await Navigator.pushNamed(context, '/saved');
              // Unsaving there changes the count here.
              if (mounted) _load();
            },
          ),
          const SizedBox(height: 18),
          MenuRow(
            icon: 'code',
            iconWidth: 23,
            iconHeight: 20,
            label: AuthMock.followingClubs,
            value: p == null ? null : _count(p.followingCount, 'club', 'clubs'),
            onTap: () => Navigator.pushReplacementNamed(context, '/clubs'),
          ),
          const SizedBox(height: 18),
          MenuRow(
            icon: 'settings',
            iconWidth: 21,
            iconHeight: 21,
            label: AuthMock.settings,
            onTap: () => Navigator.pushNamed(context, '/settings'),
          ),
          const SizedBox(height: 19),
          const Center(
            child: AppText(
              AuthMock.profileFooter,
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

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(value, 25, FontWeight.w700, AppColors.primaryDark),
        const SizedBox(height: 6.75),
        AppText(label, 11, FontWeight.w400, AppColors.primaryDark, maxLines: 1),
      ],
    );
  }
}
