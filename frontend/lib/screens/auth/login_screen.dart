import 'package:material_ui/material_ui.dart';

import '../../data/mock/auth_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// The 23 x 19 arrow used on the log in, sign-up and forgot password pages.
class AuthBackArrow extends StatelessWidget {
  const AuthBackArrow({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.maybePop(context),
        child: const AppIcon(
          'arrow_left',
          size: 23,
          height: 19,
          color: AppColors.text,
        ),
      ),
    );
  }
}

/// Page 4. Emails starting with "club" open the Club dashboard.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  bool _hidden = true;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _logIn() {
    final email = _email.text.trim().toLowerCase();
    final route = email.startsWith(AuthMock.clubEmailPrefix)
        ? '/club/overview'
        : '/discover';
    Navigator.pushNamedAndRemoveUntil(context, route, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    // This frame has no status bar at the top, so its y values are already
    // measured from the top of the safe area.
    return AppPage(
      showBack: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 26),
          const AuthBackArrow(),
          const SizedBox(height: 30),
          const AppText(AuthMock.logo, 25, FontWeight.w700, AppColors.primary),
          const SizedBox(height: 26.75),
          const AppText(
            AuthMock.loginTitle,
            28,
            FontWeight.w700,
            AppColors.text,
          ),
          const SizedBox(height: 25.12),
          const AppText(
            AuthMock.loginSubtitle,
            14,
            FontWeight.w400,
            AppColors.textMuted,
          ),
          const SizedBox(height: 23.06),
          AppTextField(
            label: AuthMock.emailLabel,
            hint: AuthMock.emailHint,
            controller: _email,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 18),
          AppTextField(
            label: AuthMock.passwordLabel,
            hint: AuthMock.passwordHint,
            obscure: _hidden,
            suffix: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _hidden = !_hidden),
              child: const AppText(
                AuthMock.show,
                12,
                FontWeight.w500,
                AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pushNamed(context, '/forgot-password'),
              child: const AppText(
                AuthMock.forgotPassword,
                12,
                FontWeight.w600,
                AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 18.5),
          AppButton(AuthMock.logIn, onPressed: _logIn),
          const SizedBox(height: 21),
          const Center(
            child: AppText(
              AuthMock.orContinueWith,
              12,
              FontWeight.w400,
              AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 21.5),
          AppButton(
            AuthMock.sso,
            style: AppButtonStyle.secondary,
            onPressed: () {},
          ),
          const SizedBox(height: 21),
          Center(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pushNamed(context, '/signup/student'),
              child: const AppText(
                AuthMock.newToCampusly,
                13,
                FontWeight.w500,
                AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 22.3),
          const InfoBanner(
            title: AuthMock.loginBannerTitle,
            body: AuthMock.loginBannerBody,
            height: 72,
            titleSize: 12,
            titleWeight: FontWeight.w500,
            gap: 7.24,
          ),
        ],
      ),
    );
  }
}
