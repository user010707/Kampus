import 'package:material_ui/material_ui.dart';

import '../../data/mock/auth_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// Page 3. The dots are an indicator only; there are no more pages.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // The photo is 345 wide in the design, 2 px wider than everything else,
    // so the right margin here is 23 and the buttons add the missing 2 px.
    return AppPage(
      showBack: false,
      padding: const EdgeInsets.fromLTRB(25, 0, 23, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 15),
          const AppText(AuthMock.logo, 25, FontWeight.w700, AppColors.primary),
          const SizedBox(height: 23.75),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              'assets/images/${AuthMock.onboardingImage}',
              height: 330,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 19.36),
          const AppText(
            AuthMock.onboardingTitle,
            32,
            FontWeight.w700,
            AppColors.text,
            lineHeight: 46,
          ),
          const SizedBox(height: 10.1),
          const AppText(
            AuthMock.onboardingBody,
            14,
            FontWeight.w400,
            AppColors.textMuted,
            lineHeight: 20,
          ),
          const SizedBox(height: 21.5),
          const AppText(
            AuthMock.onboardingDots,
            13,
            FontWeight.w600,
            AppColors.primary,
          ),
          const SizedBox(height: 22.3),
          Padding(
            padding: const EdgeInsets.only(right: 2),
            child: AppButton(
              AuthMock.getStarted,
              onPressed: () => Navigator.pushNamed(context, '/signup/student'),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(right: 2),
            child: AppButton(
              AuthMock.haveAccount,
              style: AppButtonStyle.secondary,
              onPressed: () => Navigator.pushNamed(context, '/login'),
            ),
          ),
        ],
      ),
    );
  }
}
