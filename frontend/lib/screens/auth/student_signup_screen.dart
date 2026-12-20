import 'package:material_ui/material_ui.dart';

import '../../data/mock/auth_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'login_screen.dart';

/// The Student / Club representative switch on pages 5 and 6.
/// Both labels are purple and semibold in the design.
class SignupSwitch extends StatelessWidget {
  const SignupSwitch({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return AppSegmented(
      labels: AuthMock.signupTabs,
      index: index,
      unselectedColor: AppColors.primaryDark,
      unselectedWeight: FontWeight.w600,
      onChanged: (i) {
        if (i == index) return;
        Navigator.pushReplacementNamed(
          context,
          i == 0 ? '/signup/student' : '/signup/club',
        );
      },
    );
  }
}

/// The "Show" text inside a password field.
class ShowPasswordButton extends StatelessWidget {
  const ShowPasswordButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: const AppText(
        AuthMock.show,
        12,
        FontWeight.w500,
        AppColors.primary,
      ),
    );
  }
}

/// Page 5.
class StudentSignupScreen extends StatefulWidget {
  const StudentSignupScreen({super.key});

  @override
  State<StudentSignupScreen> createState() => _StudentSignupScreenState();
}

class _StudentSignupScreenState extends State<StudentSignupScreen> {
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
          const SizedBox(height: 22.44),
          const AppText(
            AuthMock.studentTitle,
            28,
            FontWeight.w700,
            AppColors.text,
            lineHeight: 41,
          ),
          const SizedBox(height: 17.56),
          const AppText(
            AuthMock.studentSubtitle,
            14,
            FontWeight.w400,
            AppColors.textMuted,
          ),
          const SizedBox(height: 18.06),
          const SignupSwitch(index: 0),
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
            label: AuthMock.studentIdLabel,
            hint: AuthMock.studentIdHint,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 14),
          const AppDropdown(
            label: AuthMock.universityLabel,
            hint: AuthMock.universityHint,
            options: AuthMock.universities,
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
            AuthMock.passwordRule,
            11,
            FontWeight.w400,
            AppColors.textMuted,
          ),
          const SizedBox(height: 17.7),
          AppButton(
            AuthMock.createStudentAccount,
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              '/discover',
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
