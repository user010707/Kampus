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

/// Page 30: attendance report (Reports tab).
/// The event row and the Export button do nothing.
class AttendanceReportScreen extends StatelessWidget {
  const AttendanceReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: DashboardMock.reportTitle,
      bottomBar: const ClubNavBar(index: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 18),
          // Event picker row
          AppCard(
            padding: const EdgeInsets.fromLTRB(14, 15, 15, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(DashboardMock.eventName,
                          style: _ts(14, FontWeight.w600, AppColors.text)),
                      const SizedBox(height: 8),
                      Text(DashboardMock.reportEventInfo,
                          style: _ts(11, FontWeight.w400, AppColors.textMuted)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: AppIcon('chevron_down',
                      size: 9, color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: StatCard(
                  label: 'Registered', value: DashboardMock.registered),
            ),
            const SizedBox(width: 11),
            Expanded(
              child:
                  StatCard(label: 'Attended', value: DashboardMock.attended),
            ),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: StatCard(label: 'Absent', value: DashboardMock.absent),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: StatCard(
                  label: 'Attendance rate',
                  value: DashboardMock.attendanceRateExact),
            ),
          ]),
          const SizedBox(height: 16),
          // Chart card
          AppCard(
            padding: const EdgeInsets.fromLTRB(17, 19, 24, 19),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(DashboardMock.roomTitle,
                    style: _ts(17, FontWeight.w600, AppColors.text)),
                const SizedBox(height: 18),
                Text(DashboardMock.roomSub,
                    style: _ts(11, FontWeight.w400, AppColors.textMuted)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 18,
                  child: Row(children: [
                    Expanded(
                      flex: 798,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 202,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 15),
                Row(children: [
                  SizedBox(
                    width: 160,
                    child: Text(DashboardMock.legendAttended,
                        style: _ts(11, FontWeight.w500, AppColors.primaryDark)),
                  ),
                  Text(DashboardMock.legendAbsent,
                      style: _ts(11, FontWeight.w500, AppColors.textMuted)),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Turnout banner (title is 15 px here, drawn privately)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 17, 16, 15),
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(DashboardMock.turnoutTitle,
                    style: _ts(15, FontWeight.w600, AppColors.primaryDark)),
                const SizedBox(height: 9),
                Text(DashboardMock.turnoutBody,
                    style: _ts(12, FontWeight.w400, AppColors.primaryDark,
                        lineHeight: 17)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppButton(DashboardMock.exportReport, onPressed: () {}),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
