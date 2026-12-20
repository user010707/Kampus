import 'package:material_ui/material_ui.dart';

import '../../data/mock/auth_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'login_screen.dart';
import 'student_signup_screen.dart';

/// Page 6.
class ClubSignupScreen extends StatefulWidget {
  const ClubSignupScreen({super.key});

  @override
  State<ClubSignupScreen> createState() => _ClubSignupScreenState();
}

class _ClubSignupScreenState extends State<ClubSignupScreen> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      showBack: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 23),
          const AuthBackArrow(),
          const SizedBox(height: 26),
          const AppText(
            AuthMock.clubTitle,
            28,
            FontWeight.w700,
            AppColors.text,
          ),
          const SizedBox(height: 19.6),
          const AppText(
            AuthMock.clubSubtitle,
            14,
            FontWeight.w400,
            AppColors.textMuted,
            lineHeight: 20,
          ),
          const SizedBox(height: 16.53),
          const SignupSwitch(index: 1),
          const SizedBox(height: 17),
          const AppTextField(
            label: AuthMock.fullNameLabel,
            hint: AuthMock.fullNameHint,
          ),
          const SizedBox(height: 14),
          const AppTextField(
            label: AuthMock.emailLabel,
            hint: AuthMock.emailHint,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          const AppTextField(
            label: AuthMock.clubNameLabel,
            hint: AuthMock.clubNameHint,
          ),
          const SizedBox(height: 14),
          const AppDropdown(
            label: AuthMock.roleLabel,
            hint: AuthMock.roleHint,
            options: AuthMock.roles,
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: AuthMock.passwordLabel,
            hint: AuthMock.newPasswordHint,
            obscure: _hidden,
            suffix: ShowPasswordButton(
              onTap: () => setState(() => _hidden = !_hidden),
            ),
          ),
          const SizedBox(height: 17),
          const AppText(
            AuthMock.clubReviewNote,
            11,
            FontWeight.w400,
            AppColors.textMuted,
          ),
          const SizedBox(height: 17.7),
          AppButton(
            AuthMock.requestClubAccount,
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              '/club/overview',
              (_) => false,
            ),
          ),
          const SizedBox(height: 15.65),
          const AppText(
            AuthMock.terms,
            11,
            FontWeight.w400,
            AppColors.textMuted,
            lineHeight: 16,
            align: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
