import 'package:material_ui/material_ui.dart';

import '../../data/mock/auth_mock.dart';
import '../../services/api_client.dart';
import '../../services/auth_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';
import 'login_screen.dart';

/// Page 7. Send reset link calls `POST /auth/forgot-password`. While
/// developing, the server prints the link in the Flask console.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final message = await AuthApi.forgotPassword(_email.text.trim());
      if (mounted) showMessage(context, message, error: false);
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
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 77,
              height: 93,
              padding: const EdgeInsets.only(left: 22, top: 25),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const AppText(
                AuthMock.forgotIcon,
                34,
                FontWeight.w600,
                AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 23),
          const AppText(
            AuthMock.forgotTitle,
            28,
            FontWeight.w700,
            AppColors.text,
          ),
          const SizedBox(height: 23.6),
          const AppText(
            AuthMock.forgotBody,
            14,
            FontWeight.w400,
            AppColors.textMuted,
            lineHeight: 20,
          ),
          const SizedBox(height: 21.5),
          AppTextField(
            label: AuthMock.emailLabel,
            hint: AuthMock.emailHint,
            controller: _email,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 20),
          AppButton(AuthMock.sendResetLink, onPressed: _send),
          const SizedBox(height: 20),
          AppButton(
            AuthMock.backToLogin,
            style: AppButtonStyle.secondary,
            onPressed: () => Navigator.maybePop(context),
          ),
          const SizedBox(height: 16),
          Center(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pushNamed(context, '/reset-password'),
              child: const AppText(
                AuthMock.haveResetCode,
                13,
                FontWeight.w500,
                AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 20),
          const InfoBanner(
            title: AuthMock.inboxTitle,
            body: AuthMock.inboxBody,
            tone: BannerTone.white,
            height: 102,
            padding: EdgeInsets.fromLTRB(18, 19, 18, 0),
            bodySize: 13,
            bodyLineHeight: 19,
            gap: 9.43,
          ),
        ],
      ),
    );
  }
}
