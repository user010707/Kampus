import 'package:material_ui/material_ui.dart';

import '../../data/mock/clubs_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// Page 21. The Club tab on the representative side.
class ClubProfileScreen extends StatelessWidget {
  const ClubProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: ClubsMock.profileTitle,
      titleX: 57,
      trailing: AppHeaderAction(
        ClubsMock.preview,
        onTap: () => Navigator.pushNamed(context, '/club'),
      ),
      bottomBar: const ClubNavBar(index: 3),
      // Material's default text style has a taller line height than the design.
      // An empty style lets Inter use its own.
      child: DefaultTextStyle(
        style: const TextStyle(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 19),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/images/${ClubsMock.coverImage}',
                height: 100,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 17),
            const AppText(
              ClubsMock.changeCover,
              12,
              FontWeight.w500,
              AppColors.primary,
            ),
            const SizedBox(height: 18.5),
            // The design shows the filled-in values in grey.
            const AppTextField(
              label: ClubsMock.nameLabel,
              hint: '',
              initialValue: ClubsMock.clubName,
              valueColor: AppColors.textMuted,
              compact: true,
            ),
            const SizedBox(height: 17),
            const AppDropdown(
              label: ClubsMock.categoryLabel,
              hint: '',
              options: ClubsMock.categories,
              initialValue: ClubsMock.clubCategory,
              valueColor: AppColors.textMuted,
              compact: true,
              inlineChevron: true,
            ),
            const SizedBox(height: 17),
            const AppTextField(
              label: ClubsMock.aboutLabel,
              hint: '',
              initialValue: ClubsMock.aboutValue,
              valueColor: AppColors.textMuted,
              compact: true,
              maxLines: 2,
              height: 60,
            ),
            const SizedBox(height: 17),
            const AppTextField(
              label: ClubsMock.emailLabel,
              hint: '',
              initialValue: ClubsMock.emailValue,
              valueColor: AppColors.textMuted,
              compact: true,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 17),
            const AppTextField(
              label: ClubsMock.linkLabel,
              hint: '',
              initialValue: ClubsMock.linkValue,
              valueColor: AppColors.textMuted,
              compact: true,
            ),
            const SizedBox(height: 16),
            const InfoBanner(
              title: ClubsMock.profileBannerTitle,
              titleSize: 13,
              body: ClubsMock.profileBannerBody,
              gap: 8,
              padding: EdgeInsets.fromLTRB(14, 15, 8, 0),
              height: 87,
            ),
            const SizedBox(height: 16),
            AppButton(
              ClubsMock.saveChanges,
              onPressed: () => Navigator.maybePop(context),
            ),
          ],
        ),
      ),
    );
  }
}
