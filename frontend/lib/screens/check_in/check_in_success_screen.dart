import 'package:material_ui/material_ui.dart';

import '../../data/mock/dashboard_mock.dart';
import '../../routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'check_in_flow.dart';

TextStyle _ts(double size, FontWeight w, Color c, {double? lineHeight}) =>
    TextStyle(
      fontSize: size,
      fontWeight: w,
      color: c,
      height: lineHeight == null ? 1.2 : lineHeight / size,
    );

/// Page 27: successful check-in. Opened with a [CheckInOutcome].
class CheckInSuccessScreen extends StatelessWidget {
  const CheckInSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final outcome = outcomeOf(context);
    final time = outcome?.result.time;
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
                          color: AppColors.successTint,
                        ),
                        child: Center(
                          child: AppIcon(
                            'check_large',
                            size: 29,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        DashboardMock.successHeading,
                        textAlign: TextAlign.center,
                        style: _ts(26, FontWeight.w700, AppColors.text),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        DashboardMock.successSub,
                        textAlign: TextAlign.center,
                        style: _ts(14, FontWeight.w400, AppColors.textMuted),
                      ),
                      const SizedBox(height: 16),
                      CheckInDetailsBox(
                        outcome: outcome,
                        lastLine: time == null
                            ? ''
                            : DashboardMock.successTime(time),
                        lastColor: AppColors.success,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                AppButton(
                  DashboardMock.scanNext,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: 22),
                AppButton(
                  DashboardMock.viewList,
                  style: AppButtonStyle.secondary,
                  onPressed: () =>
                      Navigator.of(context)
                          .pushNamed(Routes.students, arguments: outcome.event),
                ),
                const SizedBox(height: 22),
                InfoBanner(
                  title: DashboardMock.savedTitle,
                  body: DashboardMock.savedBody,
                  tone: BannerTone.green,
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}
