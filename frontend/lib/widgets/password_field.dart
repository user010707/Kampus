import 'package:material_ui/material_ui.dart';

import '../data/mock/auth_mock.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// A password box with the purple "Show" toggle from the log in page.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
  });

  final String label;
  final String hint;
  final TextEditingController controller;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: widget.label,
      hint: widget.hint,
      controller: widget.controller,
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
    );
  }
}
