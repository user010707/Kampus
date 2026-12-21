import 'package:material_ui/material_ui.dart';

import '../../data/mock/auth_mock.dart';
import '../../services/api_client.dart';
import '../../services/profile_api.dart';
import '../../services/session.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

/// Edit my name and student ID with `PUT /profile` (Docs/API.md, endpoint 8).
/// There is no Figma page for it yet, so it reuses the sign-up form parts.
/// Pops with `true` after saving, so the profile page can reload.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _user = Session.user.value;
  late final _name = TextEditingController(text: _user?.fullName ?? '');
  late final _studentId = TextEditingController(text: _user?.studentId ?? '');
  bool _busy = false;

  // Representatives have no student ID (the server rejects an empty one for
  // students only).
  bool get _isStudent => !(_user?.isClubRepresentative ?? false);

  @override
  void dispose() {
    _name.dispose();
    _studentId.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ProfileApi.updateProfile(
        fullName: _name.text.trim(),
        studentId: _isStudent ? _studentId.text.trim() : null,
      );
      if (!mounted) return;
      showMessage(context, AuthMock.profileSaved, error: false);
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: AuthMock.editProfileTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 21),
          AppTextField(
            label: AuthMock.fullNameLabel,
            hint: AuthMock.fullNameHint,
            controller: _name,
          ),
          if (_isStudent) ...[
            const SizedBox(height: 18),
            AppTextField(
              label: AuthMock.studentIdLabel,
              hint: AuthMock.studentIdHint,
              controller: _studentId,
            ),
          ],
          const SizedBox(height: 24),
          AppButton(AuthMock.saveChanges, onPressed: _save),
        ],
      ),
    );
  }
}
