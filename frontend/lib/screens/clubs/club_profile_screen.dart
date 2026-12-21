import 'package:material_ui/material_ui.dart';

import '../../data/mock/clubs_mock.dart';
import '../../data/models/club.dart';
import '../../services/api_client.dart';
import '../../services/clubs_api.dart';
import '../../services/events_api.dart';
import '../../services/profile_api.dart';
import '../../services/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

/// Page 21. The Club tab on the representative side. Loads the
/// representative's club with `GET /clubs/<id>`; Save changes sends
/// `PUT /clubs/<id>`.
class ClubProfileScreen extends StatefulWidget {
  const ClubProfileScreen({super.key});

  @override
  State<ClubProfileScreen> createState() => _ClubProfileScreenState();
}

class _ClubProfileScreenState extends State<ClubProfileScreen> {
  final _name = TextEditingController();
  final _about = TextEditingController();
  final _email = TextEditingController();
  final _link = TextEditingController();
  List<String> _categories = const [];
  String? _category;
  String? _university;

  /// Changes when the club loads, so the category box shows its category.
  int _loaded = 0;
  bool _saving = false;

  int? get _clubId => Session.user.value?.clubId;

  @override
  void initState() {
    super.initState();
    // After the first frame, so a message can be shown straight away.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    _email.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final clubId = _clubId;
    if (clubId == null) {
      showMessage(context, ClubsMock.notClubMember);
      return;
    }
    _loadExtras();
    try {
      _show(await ClubsApi.club(clubId));
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  /// The category list, and the university name for the purple box.
  Future<void> _loadExtras() async {
    try {
      final names = await EventsApi.categories();
      if (mounted) setState(() => _categories = names);
      final profile = await ProfileApi.profile();
      if (mounted) setState(() => _university = profile.universityName);
    } on ApiException {
      // Loading the club shows the same problem, so stay quiet here.
    }
  }

  void _show(Club club) {
    if (!mounted) return;
    setState(() {
      _name.text = club.name;
      _about.text = club.description ?? '';
      _email.text = club.contactEmail ?? '';
      _link.text = club.socialLink ?? '';
      _category = club.category;
      _loaded++;
    });
  }

  Future<void> _save() async {
    final clubId = _clubId;
    if (clubId == null || _saving) return;
    setState(() => _saving = true);
    try {
      final club = await ClubsApi.update(clubId, {
        'name': _name.text.trim(),
        'category': _category,
        'description': _about.text.trim(),
        'contact_email': _email.text.trim(),
        'social_link': _link.text.trim(),
      });
      _show(club);
      if (mounted) {
        showMessage(context, ClubsMock.profileSaved, error: false);
      }
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: ClubsMock.profileTitle,
      titleX: 57,
      trailing: AppHeaderAction(
        ClubsMock.preview,
        onTap: () =>
            Navigator.pushNamed(context, '/club', arguments: _clubId),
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
            // Clubs have no cover photo yet, so the link does nothing.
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
            // The design shows the saved values in grey.
            AppTextField(
              label: ClubsMock.nameLabel,
              hint: ClubsMock.nameHint,
              controller: _name,
              valueColor: AppColors.textMuted,
              compact: true,
            ),
            const SizedBox(height: 17),
            AppDropdown(
              key: ValueKey(_loaded),
              label: ClubsMock.categoryLabel,
              hint: ClubsMock.clubCategoryHint,
              options: _categories,
              initialValue: _category,
              onChanged: (name) => _category = name,
              valueColor: AppColors.textMuted,
              compact: true,
              inlineChevron: true,
            ),
            const SizedBox(height: 17),
            AppTextField(
              label: ClubsMock.aboutLabel,
              hint: ClubsMock.aboutHint,
              controller: _about,
              valueColor: AppColors.textMuted,
              compact: true,
              maxLines: 2,
              height: 60,
            ),
            const SizedBox(height: 17),
            AppTextField(
              label: ClubsMock.emailLabel,
              hint: ClubsMock.emailHint,
              controller: _email,
              valueColor: AppColors.textMuted,
              compact: true,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 17),
            AppTextField(
              label: ClubsMock.linkLabel,
              hint: ClubsMock.linkHint,
              controller: _link,
              valueColor: AppColors.textMuted,
              compact: true,
            ),
            const SizedBox(height: 16),
            InfoBanner(
              title: ClubsMock.profileBannerTitle,
              titleSize: 13,
              body: ClubsMock.profileBannerFor(
                _university ?? 'your university',
              ),
              gap: 8,
              padding: const EdgeInsets.fromLTRB(14, 15, 8, 0),
              height: 87,
            ),
            const SizedBox(height: 16),
            AppButton(ClubsMock.saveChanges, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
