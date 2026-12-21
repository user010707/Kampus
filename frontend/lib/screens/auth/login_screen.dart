import 'package:material_ui/material_ui.dart';

import '../../data/mock/auth_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../services/api_service.dart';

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
  final _password = TextEditingController();

  bool _hidden = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _logIn() async {
    final email = _email.text.trim();
    final password = _password.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter your email and password.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await ApiService.login(
      email: email,
      password: password,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result['success'] != true) {
      setState(() {
        _errorMessage = result['message']?.toString() ?? 'Login failed.';
      });
      return;
    }

    final user = Map<String, dynamic>.from(result['user'] as Map);
    final role = user['role'];

    if (role == 'student') {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/discover',
        (_) => false,
      );
    } else if (role == 'club_representative') {
      if (user['club_status'] == 'approved') {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/club/overview',
          (_) => false,
        );
      } else {
        setState(() {
          _errorMessage =
              'Your club account is waiting for approval. Please try again later.';
        });
      }
    } else {
      setState(() {
        _errorMessage = 'Your account has an unrecognized role.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
            controller: _password,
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
          if (_errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              _errorMessage!,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12,
              ),
            ),
          ],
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
          AppButton(
            _isLoading ? 'Signing in...' : AuthMock.logIn,
            onPressed: _isLoading ? () {} : _logIn,
          ),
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

