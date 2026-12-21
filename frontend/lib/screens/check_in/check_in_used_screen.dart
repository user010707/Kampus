import 'package:material_ui/material_ui.dart';

import '../../data/mock/dashboard_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

TextStyle _ts(double size, FontWeight w, Color c, {double? lineHeight}) =>
    TextStyle(
      fontSize: size,
      fontWeight: w,
      color: c,
      height: lineHeight == null ? 1.2 : lineHeight / size,
    );

/// Page 29: ticket already used.
class CheckInUsedScreen extends StatelessWidget {
  const CheckInUsedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: DashboardMock.resultTitle,
      child: Column(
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
                    color: AppColors.primaryTint,
                  ),
                  child: Center(
                    child: AppIcon('clock', size: 34, color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: 16),
                Text(DashboardMock.usedHeading,
                    textAlign: TextAlign.center,
                    style: _ts(26, FontWeight.w700, AppColors.text)),
                const SizedBox(height: 20),
                Text(DashboardMock.usedSub,
                    textAlign: TextAlign.center,
                    style: _ts(14, FontWeight.w400, AppColors.textMuted,
                        lineHeight: 20)),
                const SizedBox(height: 13),
                Container(
                  width: double.infinity,
                  height: 168,
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(DashboardMock.studentName,
                          style: _ts(18, FontWeight.w600, AppColors.text)),
                      const SizedBox(height: 13),
                      Text(DashboardMock.studentIdLine,
                          style: _ts(12, FontWeight.w400, AppColors.textMuted)),
                      const SizedBox(height: 13),
                      Text(DashboardMock.ticketLine,
                          style: _ts(12, FontWeight.w400, AppColors.textMuted)),
                      const SizedBox(height: 13),
                      Text(DashboardMock.eventName,
                          style: _ts(13, FontWeight.w600, AppColors.text)),
                      const SizedBox(height: 13),
                      Text(DashboardMock.usedFirst,
                          style: _ts(12, FontWeight.w400, AppColors.primaryDark)),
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
            onPressed: () => Navigator.of(context).pushNamed('/club/students'),
          ),
          const SizedBox(height: 22),
          InfoBanner(
            title: DashboardMock.onceTitle,
            body: DashboardMock.onceBody,
            tone: BannerTone.purple,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
