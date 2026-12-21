import 'package:material_ui/material_ui.dart';

import '../../data/mock/auth_mock.dart';
import '../../services/api_client.dart';
import '../../services/profile_api.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';
import '../../widgets/password_field.dart';

/// Change my password with `PUT /profile/password` (Docs/API.md,
/// endpoint 9). There is no Figma page for it yet.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    if (_new.text != _confirm.text) {
      showMessage(context, AuthMock.passwordsDontMatch);
      return;
    }
    setState(() => _busy = true);
    try {
      final message = await ProfileApi.changePassword(_current.text, _new.text);
      if (!mounted) return;
      showMessage(context, message, error: false);
      Navigator.pop(context);
    } on ApiException catch (e) {
      // A wrong current password is a 400, so it doesn't log the user out.
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: AuthMock.changePasswordTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 21),
          PasswordField(
            label: AuthMock.currentPasswordLabel,
            hint: AuthMock.currentPasswordHint,
            controller: _current,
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
          AppButton(AuthMock.updatePassword, onPressed: _save),
        ],
      ),
    );
  }
}
