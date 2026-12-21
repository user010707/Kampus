import 'package:material_ui/material_ui.dart';

import '../../data/mock/auth_mock.dart';
import '../../services/api_client.dart';
import '../../services/auth_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';
import '../../widgets/password_field.dart';
import 'login_screen.dart';

/// Set a new password with `POST /auth/reset-password` (Docs/API.md,
/// endpoint 6). There is no Figma page for it yet.
///
/// The app does not open `kampus://` links yet, so the user pastes the link
/// from the email (while developing, the Flask console prints it).
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _link = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _link.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  /// Accepts the whole link or only the code after `token=`.
  static String tokenFrom(String text) {
    final trimmed = text.trim();
    final at = trimmed.indexOf('token=');
    if (at == -1) return trimmed;
    final token = trimmed.substring(at + 'token='.length);
    final end = token.indexOf('&');
    return end == -1 ? token : token.substring(0, end);
  }

  Future<void> _reset() async {
    if (_busy) return;
    final token = tokenFrom(_link.text);
    if (token.isEmpty) {
      showMessage(context, AuthMock.resetCodeMissing);
      return;
    }
    if (_new.text != _confirm.text) {
      showMessage(context, AuthMock.passwordsDontMatch);
      return;
    }
    setState(() => _busy = true);
    try {
      final message = await AuthApi.resetPassword(token, _new.text);
      if (!mounted) return;
      showMessage(context, message, error: false);
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
          const SizedBox(height: 27),
          const AppText(
            AuthMock.resetTitle,
            28,
            FontWeight.w700,
            AppColors.text,
          ),
          const SizedBox(height: 16),
          const AppText(
            AuthMock.resetBody,
            14,
            FontWeight.w400,
            AppColors.textMuted,
            lineHeight: 20,
          ),
          const SizedBox(height: 21.5),
          AppTextField(
            label: AuthMock.resetCodeLabel,
            hint: AuthMock.resetCodeHint,
            controller: _link,
          ),
          const SizedBox(height: 18),
          PasswordField(
            label: AuthMock.newPasswordLabel,
            hint: AuthMock.passwordRuleHint,
            controller: _new,
          ),
          const SizedBox(height: 18),
          PasswordField(
            label: AuthMock.confirmPasswordLabel,
            hint: AuthMock.confirmPasswordHint,
            controller: _confirm,
          ),
          const SizedBox(height: 24),
          AppButton(AuthMock.updatePassword, onPressed: _reset),
        ],
      ),
    );
  }
}
