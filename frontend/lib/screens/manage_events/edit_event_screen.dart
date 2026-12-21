import 'package:material_ui/material_ui.dart';

import '../../data/mock/clubs_mock.dart';
import '../../data/models/event.dart';
import '../../services/api_client.dart';
import '../../services/events_api.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';
import 'create_event_screen.dart';

/// Page 23. Opened with the [Event] as the route's arguments, from Manage
/// events or from Delete event. Saving sends `PUT /events/<id>` and goes back
/// with `true` so the list reloads.
///
/// Only a published event was designed. A draft gets the controls of Create
/// an event (Save draft, Publish event), because nothing else can publish it.
class EditEventScreen extends StatefulWidget {
  const EditEventScreen({super.key});

  @override
  State<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends State<EditEventScreen> {
  final _form = GlobalKey<EventFormState>();
  bool _saving = false;

  Event? get _event => ModalRoute.of(context)?.settings.arguments as Event?;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Nothing to edit when opened without an event.
    if (_event == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.maybePop(context);
      });
    }
  }

  Future<void> _save(Event event, {bool publish = false}) async {
    if (_saving) return;
    final fields = _form.currentState!.read();
    if (fields == null) return;
    setState(() => _saving = true);
    try {
      await EventsApi.update(event.eventId, {
        ...fields,
        if (publish) 'status': 'published',
      });
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = _event;
    if (event == null) return const AppPage(child: SizedBox.shrink());
    final draft = event.isDraft;
    return AppPage(
      title: ClubsMock.editTitle,
      titleX: 57,
      trailing: draft
          ? AppHeaderAction(ClubsMock.saveDraft, onTap: () => _save(event))
          : AppHeaderAction(
              ClubsMock.cancel,
              onTap: () => Navigator.maybePop(context),
            ),
      child: EventForm(
        key: _form,
        initial: event,
        coverLink: ClubsMock.changeCover,
        note: draft
            ? ClubsMock.createNote
            : ClubsMock.editNote(event.registeredCount),
        buttonLabel: draft ? ClubsMock.publish : ClubsMock.saveChanges,
        onSubmit: () => _save(event, publish: draft),
      ),
    );
  }
}
