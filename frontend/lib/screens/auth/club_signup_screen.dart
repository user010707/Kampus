import 'package:material_ui/material_ui.dart';

import '../../data/mock/auth_mock.dart';
import '../../services/auth_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'login_screen.dart';
import 'student_signup_screen.dart';

/// Page 6. Creates the account and a pending club with
/// `POST /auth/register/club`.
///
/// The design has no University field, but the server needs one. With one
/// university in the database it is used without asking. With more, a
/// University dropdown appears under the email (Docs/API.md, open question 1).
class ClubSignupScreen extends StatefulWidget {
  const ClubSignupScreen({super.key});

  @override
  State<ClubSignupScreen> createState() => _ClubSignupScreenState();
}

class _ClubSignupScreenState extends State<ClubSignupScreen>
    with UniversityPicker {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _clubName = TextEditingController();
  final _password = TextEditingController();
  String? _role;
  bool _hidden = true;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _clubName.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _request() async {
    if (_busy) return;
    setState(() => _busy = true);
    await submitSignup(
      this,
      () => AuthApi.registerClub(
        fullName: _name.text.trim(),
        email: _email.text.trim(),
        universityId: universityId,
        clubName: _clubName.text.trim(),
        clubRole: _role,
        password: _password.text,
      ),
    );
    if (mounted) setState(() => _busy = false);
  }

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
          AppTextField(
            label: AuthMock.fullNameLabel,
            hint: AuthMock.fullNameHint,
            controller: _name,
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: AuthMock.emailLabel,
            hint: AuthMock.emailHint,
            controller: _email,
            keyboardType: TextInputType.emailAddress,
          ),
          if (universities.length > 1) ...[
            const SizedBox(height: 14),
            AppDropdown(
              label: AuthMock.universityLabel,
              hint: AuthMock.universityHint,
              options: universityNames,
              onChanged: (name) => universityName = name,
            ),
          ],
          const SizedBox(height: 14),
          AppTextField(
            label: AuthMock.clubNameLabel,
            hint: AuthMock.clubNameHint,
            controller: _clubName,
          ),
          const SizedBox(height: 14),
          AppDropdown(
            label: AuthMock.roleLabel,
            hint: AuthMock.roleHint,
            options: AuthMock.roles,
            onChanged: (role) => _role = role,
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: AuthMock.passwordLabel,
            hint: AuthMock.newPasswordHint,
            controller: _password,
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
          AppButton(AuthMock.requestClubAccount, onPressed: _request),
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
