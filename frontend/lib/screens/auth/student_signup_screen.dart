import 'package:material_ui/material_ui.dart';

import '../../data/mock/auth_mock.dart';
import '../../data/models/user.dart';
import '../../services/api_client.dart';
import '../../services/auth_api.dart';
import '../../services/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';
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

/// Loads `GET /universities` for the University dropdown of both sign-up
/// forms, and turns the picked name back into its id.
mixin UniversityPicker<T extends StatefulWidget> on State<T> {
  List<University> universities = const [];
  String? universityName;

  List<String> get universityNames => [for (final u in universities) u.name];

  int? get universityId {
    for (final u in universities) {
      if (u.name == universityName) return u.id;
    }
    // With only one university there is nothing to pick.
    return universities.length == 1 ? universities.first.id : null;
  }

  @override
  void initState() {
    super.initState();
    _loadUniversities();
  }

  Future<void> _loadUniversities() async {
    try {
      final list = await AuthApi.universities();
      if (mounted) setState(() => universities = list);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }
}

/// Sends a sign-up request, then opens the home screen or shows the error.
Future<void> submitSignup(
  State state,
  Future<AppUser> Function() request,
) async {
  try {
    final user = await request();
    if (!state.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      state.context,
      Session.homeRoute(user),
      (_) => false,
    );
  } on ApiException catch (e) {
    if (state.mounted) showMessage(state.context, e.message);
  }
}

/// Page 5. Creates the account with `POST /auth/register/student`.
class StudentSignupScreen extends StatefulWidget {
  const StudentSignupScreen({super.key});

  @override
  State<StudentSignupScreen> createState() => _StudentSignupScreenState();
}

class _StudentSignupScreenState extends State<StudentSignupScreen>
    with UniversityPicker {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _studentId = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _studentId.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_busy) return;
    setState(() => _busy = true);
    await submitSignup(
      this,
      () => AuthApi.registerStudent(
        fullName: _name.text.trim(),
        email: _email.text.trim(),
        studentId: _studentId.text.trim(),
        universityId: universityId,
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
          const SizedBox(height: 14),
          AppTextField(
            label: AuthMock.studentIdLabel,
            hint: AuthMock.studentIdHint,
            controller: _studentId,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 14),
          AppDropdown(
            label: AuthMock.universityLabel,
            hint: AuthMock.universityHint,
            options: universityNames,
            onChanged: (name) => universityName = name,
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
            AuthMock.passwordRule,
            11,
            FontWeight.w400,
            AppColors.textMuted,
          ),
          const SizedBox(height: 17.7),
          AppButton(AuthMock.createStudentAccount, onPressed: _create),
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
