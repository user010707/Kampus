import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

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

const _frameBorder = Color(0xFFA89FF7);

/// Page 26: QR scanner (static picture, no real camera yet).
class ScannerScreen extends StatelessWidget {
  const ScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: DashboardMock.scanTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          // Event card
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(DashboardMock.eventName,
                    style: _ts(17, FontWeight.w700, AppColors.text)),
                const SizedBox(height: 9),
                Text(DashboardMock.eventPlace,
                    style: _ts(12, FontWeight.w400, AppColors.textMuted)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          // Camera preview.
          // TODO: replace with real scanner
          // Tap = success (page 27), long press = already used (page 29).
          GestureDetector(
            onTap: () =>
                Navigator.of(context).pushNamed('/club/check-in/success'),
            onLongPress: () =>
                Navigator.of(context).pushNamed('/club/check-in/used'),
            child: Container(
              height: 350,
              decoration: BoxDecoration(
                color: AppColors.text,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 36),
                  Text(DashboardMock.scanHint,
                      style: _ts(13, FontWeight.w500, Colors.white)),
                  const SizedBox(height: 22),
                  Container(
                    width: 206,
                    height: 206,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _frameBorder, width: 3),
                    ),
                    child: Center(
                      child: QrImageView(
                        data: DashboardMock.ticketCode,
                        size: 142,
                        padding: EdgeInsets.zero,
                        backgroundColor: Colors.white,
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: AppColors.text,
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 21),
                  Text(DashboardMock.cameraPreview,
                      style: _ts(10, FontWeight.w400, Colors.white)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 19),
          // Tips
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(width: 1),
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: AppIcon('scan', size: 22, color: AppColors.primary),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  DashboardMock.scanTips,
                  style: _ts(12, FontWeight.w400, AppColors.textMuted,
                      lineHeight: 17),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          // Count bar
          Container(
            height: 54,
            padding: const EdgeInsets.fromLTRB(16, 0, 17, 0),
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(DashboardMock.checkedInCount,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _ts(15, FontWeight.w600, AppColors.primaryDark)),
                ),
                Text(DashboardMock.registeredCount,
                    style: _ts(11, FontWeight.w500, AppColors.primaryDark)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppButton(
            DashboardMock.enterManually,
            style: AppButtonStyle.secondary,
            onPressed: () =>
                Navigator.of(context).pushNamed('/club/check-in/invalid'),
          ),
          const SizedBox(height: 19),
          // Flashlight: tapping does nothing.
          Center(
            child: Text(DashboardMock.flashlight,
                style: _ts(11, FontWeight.w400, AppColors.textMuted)),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
