import 'package:flutter/material.dart';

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

/// Page 27: successful check-in.
class CheckInSuccessScreen extends StatelessWidget {
  const CheckInSuccessScreen({super.key});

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
                    color: AppColors.successTint,
                  ),
                  child: Center(
                    child: AppIcon('check_large',
                        size: 29, color: AppColors.success),
                  ),
                ),
                const SizedBox(height: 16),
                Text(DashboardMock.successHeading,
                    textAlign: TextAlign.center,
                    style: _ts(26, FontWeight.w700, AppColors.text)),
                const SizedBox(height: 20),
                Text(DashboardMock.successSub,
                    textAlign: TextAlign.center,
                    style: _ts(14, FontWeight.w400, AppColors.textMuted)),
                const SizedBox(height: 16),
                _DetailsBox(
                  lastLine: DashboardMock.successTime,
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
            onPressed: () => Navigator.of(context).pushNamed('/club/students'),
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

class _DetailsBox extends StatelessWidget {
  final String lastLine;
  final Color lastColor;
  const _DetailsBox({required this.lastLine, required this.lastColor});

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Text(lastLine, style: _ts(12, FontWeight.w400, lastColor)),
        ],
      ),
    );
  }
}
