import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'common.dart';

/// A short message at the bottom of the screen, for server errors and
/// confirmations. The design has no error state, so this is the plain one.
void showMessage(BuildContext context, String text, {bool error = true}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: error ? AppColors.danger : AppColors.text,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: AppText(text, 13, FontWeight.w500, AppColors.surface),
      ),
    );
}
