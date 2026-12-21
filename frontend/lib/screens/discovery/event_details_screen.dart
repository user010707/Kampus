import 'package:material_ui/material_ui.dart';

import '../../data/mock/discovery_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: DiscoveryMock.eventDetailsTitle,
      padding: const EdgeInsets.fromLTRB(25, 12, 25, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Event image
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              'assets/images/innovation_summit.jpg',
              width: double.infinity,
              height: 205,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(height: 18),

          // Event tags
          Wrap(
            spacing: 9,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: AppText(
                  DiscoveryMock.eventTags[0],
                  11,
                  FontWeight.w600,
                  AppColors.primary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: AppText(
                  DiscoveryMock.eventTags[1],
                  11,
                  FontWeight.w600,
                  AppColors.success,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Event title
          AppText(
            DiscoveryMock.eventTitleLine1,
            27,
            FontWeight.w700,
            AppColors.text,
          ),
          AppText(
            DiscoveryMock.eventTitleLine2,
            27,
            FontWeight.w700,
            AppColors.text,
          ),

          const SizedBox(height: 18),

          // Event information
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AppIcon(
                      'calendar',
                      size: 19,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppText(
                        DiscoveryMock.eventDateTime,
                        12,
                        FontWeight.w600,
                        AppColors.text,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const AppIcon('ticket', size: 19, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppText(
                        DiscoveryMock.eventLocation,
                        12,
                        FontWeight.w500,
                        AppColors.text,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 23),

          // Description
          AppText(
            DiscoveryMock.eventDescriptionHeading,
            18,
            FontWeight.w700,
            AppColors.text,
          ),

          const SizedBox(height: 9),

          AppText(
            DiscoveryMock.eventDescription,
            13,
            FontWeight.w400,
            AppColors.textMuted,
            lineHeight: 1.6,
          ),

          const SizedBox(height: 20),

          // Club information
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, '/club');
            },
            child: AppCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: AppIcon(
                        'code',
                        size: 21,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          DiscoveryMock.eventClub,
                          13,
                          FontWeight.w700,
                          AppColors.text,
                        ),
                        const SizedBox(height: 4),
                        AppText(
                          DiscoveryMock.eventAttendance,
                          11,
                          FontWeight.w400,
                          AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                  const AppIcon(
                    'chevron_right',
                    size: 18,
                    color: AppColors.iconMuted,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          // Register button
          AppButton(
            DiscoveryMock.registerLabel,
            onPressed: () {
              Navigator.pushNamed(context, '/ticket');
            },
          ),

          const SizedBox(height: 12),

          Center(
            child: AppText(
              DiscoveryMock.ticketFooter,
              11,
              FontWeight.w400,
              AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
