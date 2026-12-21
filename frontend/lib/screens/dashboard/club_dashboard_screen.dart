import 'package:flutter/material.dart';

import '../../data/mock/dashboard_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

TextStyle _ts(double size, FontWeight w, Color c) =>
    TextStyle(fontSize: size, fontWeight: w, color: c, height: 1.2);

/// Page 20: club dashboard (Overview tab).
class ClubDashboardScreen extends StatelessWidget {
  const ClubDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: const ClubNavBar(index: 0),
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 393),
            child: SingleChildScrollView(
              // 14 = 58 (label y) - 44 (status bar drawn by the phone)
              padding: const EdgeInsets.fromLTRB(25, 14, 25, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(),
                  const SizedBox(height: 19),
                  _periodRow(),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                      child: StatCard(
                        label: 'Registrations',
                        value: DashboardMock.registrations,
                        change: DashboardMock.registrationsChange,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: StatCard(
                        label: 'Attendance rate',
                        value: DashboardMock.attendanceRate,
                        change: DashboardMock.attendanceChange,
                      ),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                      child: StatCard(
                        label: 'Events hosted',
                        value: DashboardMock.eventsHosted,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: StatCard(
                        label: 'Club followers',
                        value: DashboardMock.followers,
                      ),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _weekCard(),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(DashboardMock.nextTitle,
                          style: _ts(17, FontWeight.w600, AppColors.text)),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pushNamed('/club/events'),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(DashboardMock.manage,
                              style: _ts(11, FontWeight.w600, AppColors.primary)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 19),
                  _nextEventCard(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(DashboardMock.workspaceLabel,
                  style: _ts(10, FontWeight.w600, AppColors.primary)),
              const SizedBox(height: 7),
              Text(DashboardMock.clubName,
                  style: _ts(23, FontWeight.w700, AppColors.text)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 11),
          child: AppIcon('code_large', size: 31, color: AppColors.primary),
        ),
      ],
    );
  }

  // "This semester" row: does nothing (no open state was designed).
  Widget _periodRow() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          AppIcon('calendar', size: 16, color: AppColors.primaryDark),
          const SizedBox(width: 9),
          Text(DashboardMock.period,
              style: _ts(12, FontWeight.w500, AppColors.primaryDark)),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: AppIcon('chevron_down', size: 9, color: AppColors.primaryDark),
          ),
          const SizedBox(width: 11),
        ],
      ),
    );
  }

  Widget _weekCard() {
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(17, 19, 18, 19),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(DashboardMock.weekTitle,
                    style: _ts(17, FontWeight.w600, AppColors.text)),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(DashboardMock.weekChange,
                      style: _ts(11, FontWeight.w600, AppColors.primary)),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 5, 0),
              child: Column(
                children: [
                  SizedBox(
                    height: 86,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < DashboardMock.weekBarHeights.length; i++)
                          Container(
                            width: 22,
                            height: DashboardMock.weekBarHeights[i],
                            decoration: BoxDecoration(
                              color: i == DashboardMock.weekHighlight
                                  ? AppColors.primary
                                  : AppColors.barTint,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final d in DashboardMock.weekDays)
                        SizedBox(
                          width: 22,
                          child: Center(
                            child: Text(d,
                                style: _ts(10, FontWeight.w500, AppColors.textMuted)),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nextEventCard(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(14, 15, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DashboardMock.nextEventName,
                style: _ts(15, FontWeight.w600, AppColors.text)),
            const SizedBox(height: 11),
            Text(DashboardMock.nextEventInfo,
                style: _ts(11, FontWeight.w400, AppColors.textMuted)),
            const SizedBox(height: 9),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                DashboardMock.openScanner,
                onPressed: () => Navigator.of(context).pushNamed('/club/scanner'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

