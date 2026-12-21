import 'package:material_ui/material_ui.dart';

import '../../data/mock/dashboard_mock.dart';
import '../../routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'check_in_flow.dart';

TextStyle _ts(double size, FontWeight w, Color c) =>
    TextStyle(fontSize: size, fontWeight: w, color: c, height: 1.2);

/// Page 28: invalid ticket. Opened with a [CheckInOutcome].
class CheckInInvalidScreen extends StatelessWidget {
  const CheckInInvalidScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final outcome = outcomeOf(context);
    return AppPage(
      title: DashboardMock.resultTitle,
      child: outcome == null
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                AppCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.dangerTint,
                        ),
                        child: Center(
                          child: AppIcon(
                            'close',
                            size: 24,
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        DashboardMock.invalidHeading,
                        textAlign: TextAlign.center,
                        style: _ts(26, FontWeight.w700, AppColors.text),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        outcome.result.message,
                        textAlign: TextAlign.center,
                        style: _ts(14, FontWeight.w400, AppColors.textMuted),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        // A minimum, so a long event title grows the box.
                        constraints: const BoxConstraints(minHeight: 78),
                        padding: const EdgeInsets.fromLTRB(16, 17, 16, 14),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              outcome.event.title,
                              style: _ts(13, FontWeight.w600, AppColors.text),
                            ),
                            const SizedBox(height: 13),
                            Text(
                              DashboardMock.invalidHint,
                              style: _ts(12, FontWeight.w400, AppColors.danger),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                AppButton(
                  DashboardMock.tryAnother,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: 22),
                AppButton(
                  DashboardMock.findManually,
                  style: AppButtonStyle.secondary,
                  onPressed: () =>
                      Navigator.of(context)
                          .pushNamed(Routes.students, arguments: outcome.event),
                ),
                const SizedBox(height: 22),
                InfoBanner(
                  title: DashboardMock.helpTitle,
                  body: DashboardMock.helpBody,
                  tone: BannerTone.red,
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}
