import 'package:material_ui/material_ui.dart';

import '../../data/mock/clubs_mock.dart';
import '../../data/models/event.dart';
import '../../services/api_client.dart';
import '../../services/events_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

/// Page 22. Opened from Create event on Manage events. Save draft and Publish
/// event send `POST /events`, then go back with `true` so the list reloads.
class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _form = GlobalKey<EventFormState>();
  bool _saving = false;

  Future<void> _save(String status) async {
    if (_saving) return;
    final fields = _form.currentState!.read();
    if (fields == null) return;
    setState(() => _saving = true);
    try {
      await EventsApi.create({...fields, 'status': status});
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: ClubsMock.createTitle,
      titleX: 57,
      trailing: AppHeaderAction(
        ClubsMock.saveDraft,
        onTap: () => _save('draft'),
      ),
      child: EventForm(
        key: _form,
        coverLink: ClubsMock.addCover,
        note: ClubsMock.createNote,
        buttonLabel: ClubsMock.publish,
        onSubmit: () => _save('published'),
      ),
    );
  }
}

/// The event form shared by Create an event (page 22) and Edit event
/// (page 23). Without [initial] the fields are empty and show grey hints.
/// With it they are pre-filled, and the values stay grey as drawn.
///
/// The page reads what was entered with `EventFormState.read`.
class EventForm extends StatefulWidget {
  const EventForm({
    super.key,
    required this.coverLink,
    required this.note,
    required this.buttonLabel,
    required this.onSubmit,
    this.initial,
  });

  final String coverLink;
  final String note;
  final String buttonLabel;
  final VoidCallback onSubmit;
  final Event? initial;

  @override
  State<EventForm> createState() => EventFormState();
}

class EventFormState extends State<EventForm> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _venue;
  late final TextEditingController _capacity;
  List<String> _categories = const [];
  String? _category;
  DateTime? _date;
  TimeOfDay? _start;
  TimeOfDay? _end;

  @override
  void initState() {
    super.initState();
    final event = widget.initial;
    _title = TextEditingController(text: event?.title);
    _description = TextEditingController(text: event?.description);
    _venue = TextEditingController(text: event?.location);
    _capacity = TextEditingController(
      text: event?.capacity == null
          ? null
          : ClubsMock.capacityValue(event!.capacity!),
    );
    _category = event?.category;
    if (event != null) {
      _date = event.eventDate;
      _start = TimeOfDay.fromDateTime(event.eventDate);
      // An event saved without an end time shows its start twice.
      _end = TimeOfDay.fromDateTime(event.endDate ?? event.eventDate);
    }
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final names = await EventsApi.categories();
      if (mounted) setState(() => _categories = names);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _venue.dispose();
    _capacity.dispose();
    super.dispose();
  }

  /// The fields for `POST /events` or `PUT /events/<id>`, without `status`.
  /// Shows a message and returns null when the date, time or capacity is
  /// missing or wrong. The backend checks the rest.
  Map<String, dynamic>? read() {
    final date = _date;
    final start = _start;
    final end = _end;
    if (date == null) return _problem(ClubsMock.needDate);
    if (start == null || end == null) return _problem(ClubsMock.needTime);

    // "300 students" is shown on Edit event, so keep only the digits.
    final capacityText = _capacity.text.trim();
    final digits = RegExp(r'\d+').firstMatch(capacityText)?.group(0);
    if (capacityText.isNotEmpty && digits == null) {
      return _problem(ClubsMock.capacityNotNumber);
    }

    DateTime at(TimeOfDay time) =>
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    return {
      'title': _title.text.trim(),
      'description': _description.text.trim(),
      'category': _category,
      'event_date': toApiDate(at(start)),
      'end_date': toApiDate(at(end)),
      'location': _venue.text.trim(),
      'capacity': digits == null ? null : int.parse(digits),
      // Free entry is the only admission the design offers.
      'price': 0,
    };
  }

  Null _problem(String message) {
    showMessage(context, message);
    return null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final start = await showTimePicker(
      context: context,
      initialTime: _start ?? const TimeOfDay(hour: 10, minute: 0),
      helpText: 'Start time',
    );
    if (start == null || !mounted) return;
    final end = await showTimePicker(
      context: context,
      initialTime: _end ?? start,
      helpText: 'End time',
    );
    if (end == null || !mounted) return;
    setState(() {
      _start = start;
      _end = end;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Pre-filled values are grey in the design. Typed values are dark.
    final valueColor = widget.initial == null
        ? AppColors.text
        : AppColors.textMuted;
    final start = _start;
    final end = _end;
    // Material's default text style has a taller line height than the design.
    // An empty style lets Inter use its own.
    return DefaultTextStyle(
      style: const TextStyle(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 17),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/images/${ClubsMock.coverImage}',
              height: 95,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 15),
          // The cover links do nothing: events have no cover photo yet.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppText(
                  widget.coverLink,
                  12,
                  FontWeight.w600,
                  AppColors.primary,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: AppText(
                  ClubsMock.coverSize,
                  10,
                  FontWeight.w400,
                  AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.5),
          AppTextField(
            label: ClubsMock.eventTitleLabel,
            hint: ClubsMock.eventTitleHint,
            controller: _title,
            valueColor: valueColor,
            compact: true,
          ),
          const SizedBox(height: 15),
          AppTextField(
            label: ClubsMock.descriptionLabel,
            hint: ClubsMock.descriptionHint,
            controller: _description,
            valueColor: valueColor,
            compact: true,
          ),
          const SizedBox(height: 15),
          AppDropdown(
            label: ClubsMock.categoryLabel,
            hint: ClubsMock.categoryHint,
            options: _categories,
            initialValue: _category,
            onChanged: (name) => _category = name,
            valueColor: valueColor,
            compact: true,
            inlineChevron: true,
          ),
          const SizedBox(height: 15),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _PickerField(
                  label: ClubsMock.dateLabel,
                  hint: ClubsMock.dateHint,
                  value: _date == null ? null : formatEventDay(_date!),
                  valueColor: valueColor,
                  onTap: _pickDate,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: _PickerField(
                  label: ClubsMock.timeLabel,
                  hint: ClubsMock.timeHint,
                  value: start == null || end == null
                      ? null
                      : '${formatEventHour(start.hour, start.minute)} – '
                            '${formatEventHour(end.hour, end.minute)}',
                  valueColor: valueColor,
                  onTap: _pickTime,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          AppTextField(
            label: ClubsMock.venueLabel,
            hint: ClubsMock.venueHint,
            controller: _venue,
            valueColor: valueColor,
            compact: true,
          ),
          const SizedBox(height: 15),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  label: ClubsMock.capacityLabel,
                  hint: ClubsMock.capacityHint,
                  controller: _capacity,
                  valueColor: valueColor,
                  compact: true,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 11),
              // Free entry is the only option, and it is grey on both pages.
              Expanded(
                child: AppDropdown(
                  label: ClubsMock.admissionLabel,
                  hint: '',
                  options: ClubsMock.admissionOptions,
                  initialValue: ClubsMock.admissionOptions.first,
                  valueColor: AppColors.textMuted,
                  compact: true,
                  inlineChevron: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          AppText(widget.note, 11, FontWeight.w400, AppColors.textMuted),
          const SizedBox(height: 15.7),
          AppButton(widget.buttonLabel, onPressed: widget.onSubmit),
        ],
      ),
    );
  }
}

/// Label + box that opens a picker. Shows [hint] in grey until a value is set.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.hint,
    required this.value,
    required this.valueColor,
    required this.onTap,
  });

  final String label;
  final String hint;
  final String? value;
  final Color valueColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppFieldLabel(label, compact: true),
        SizedBox(height: fieldLabelGap(true)),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AppFieldBox(
            compact: true,
            child: AppText(
              value ?? hint,
              12,
              FontWeight.w400,
              value == null ? AppColors.textMuted : valueColor,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}
