import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/mock/dashboard_mock.dart';
import '../../data/models/check_in.dart';
import '../../data/models/event.dart';
import '../../services/api_client.dart';
import '../../services/check_in_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';
import 'check_in_flow.dart';

TextStyle _ts(double size, FontWeight w, Color c) =>
    TextStyle(fontSize: size, fontWeight: w, color: c, height: 1.2);

/// Page 31: registered students of the [Event] passed as the route argument,
/// from `GET /events/<event_id>/students`. The chips and the search ask the
/// server; "Load more students" asks for the next page. Tapping an absent
/// student checks them in with their ticket ("Find student manually").
/// Export does nothing.
class RegisteredStudentsScreen extends StatefulWidget {
  const RegisteredStudentsScreen({super.key});

  @override
  State<RegisteredStudentsScreen> createState() =>
      _RegisteredStudentsScreenState();
}

class _RegisteredStudentsScreenState extends State<RegisteredStudentsScreen> {
  Event? _event;
  int _filter = 0; // 0 all, 1 checked in, 2 absent
  String _query = '';
  Timer? _typing;

  StudentPage? _counts;
  List<RegisteredStudent> _students = const [];
  int _page = 1;
  bool _hasMore = false;

  // Counts loads, so an answer for an old chip or search is ignored.
  int _load = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final argument = ModalRoute.of(context)?.settings.arguments;
      if (argument is! Event) return;
      setState(() => _event = argument);
      _reload();
    });
  }

  @override
  void dispose() {
    _typing?.cancel();
    super.dispose();
  }

  /// Page 1 again, for a new chip, search, or after a check-in.
  Future<void> _reload() => _fetch(1);

  Future<void> _fetch(int page) async {
    final event = _event;
    if (event == null) return;
    final load = ++_load;
    try {
      final result = await CheckInApi.students(
        event.eventId,
        status: DashboardMock.chipStatuses[_filter],
        search: _query,
        page: page,
      );
      if (!mounted || load != _load) return;
      setState(() {
        _counts = result;
        _page = page;
        _hasMore = result.hasMore;
        _students = page == 1 ? result.items : [..._students, ...result.items];
      });
    } on ApiException catch (e) {
      if (mounted && load == _load) showMessage(context, e.message);
    }
  }

  void _selectChip(int index) {
    if (index == _filter) return;
    setState(() => _filter = index);
    _reload();
  }

  void _onSearch(String text) {
    _query = text;
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 300), _reload);
  }

  Future<void> _checkIn(RegisteredStudent student) async {
    final event = _event;
    if (event == null || student.checkedIn) return;
    await checkInTicket(context, event, student.ticketCode);
    if (mounted) _reload();
  }

  /// How many students the selected chip has in all.
  int get _total {
    final counts = _counts;
    if (counts == null) return 0;
    return switch (_filter) {
      1 => counts.checkedIn,
      2 => counts.absent,
      _ => counts.registered,
    };
  }

  @override
  Widget build(BuildContext context) {
    final event = _event;
    return AppPage(
      title: DashboardMock.studentsTitle,
      trailing: Text(
        DashboardMock.export,
        style: _ts(12, FontWeight.w600, AppColors.primary),
      ),
      // The design highlights "Events" on this page.
      bottomBar: const ClubNavBar(index: 1),
      child: event == null
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Text(
                  event.title,
                  style: _ts(18, FontWeight.w700, AppColors.text),
                ),
                const SizedBox(height: 18),
                _summary(),
                const SizedBox(height: 16),
                _search(),
                const SizedBox(height: 16),
                Row(
                  children: [
                    for (var i = 0; i < DashboardMock.chips.length; i++) ...[
                      if (i > 0) const SizedBox(width: 10),
                      AppChip(
                        DashboardMock.chips[i],
                        selected: _filter == i,
                        small: true,
                        onTap: () => _selectChip(i),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        DashboardMock.studentListTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _ts(17, FontWeight.w600, AppColors.text),
                      ),
                    ),
                    if (_counts != null)
                      Text(
                        DashboardMock.showing(_students.length, _total),
                        style: _ts(11, FontWeight.w600, AppColors.primary),
                      ),
                  ],
                ),
                const SizedBox(height: 19),
                for (final s in _students) ...[
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _checkIn(s),
                    child: _StudentRow(student: s),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_hasMore) ...[
                  const SizedBox(height: 1),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _fetch(_page + 1),
                    child: Center(
                      child: Text(
                        DashboardMock.loadMore,
                        style: _ts(12, FontWeight.w600, AppColors.primary),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
    );
  }

  Widget _summary() {
    final counts = _counts;
    Widget stat(int? value, String label) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value == null ? '' : '$value',
          style: _ts(24, FontWeight.w700, AppColors.primaryDark),
        ),
        const SizedBox(height: 8),
        Text(label, style: _ts(10, FontWeight.w400, AppColors.primaryDark)),
      ],
    );
    return Container(
      height: 85,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: stat(counts?.registered, DashboardMock.registeredLabel),
          ),
          SizedBox(
            width: 107,
            child: stat(counts?.checkedIn, DashboardMock.checkedInLabel),
          ),
          Expanded(child: stat(counts?.absent, DashboardMock.absentLabel)),
        ],
      ),
    );
  }

  Widget _search() {
    return Container(
      height: 45,
      padding: const EdgeInsets.only(left: 14, right: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const AppIcon('search', size: 18, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              onChanged: _onSearch,
              style: _ts(12, FontWeight.w400, AppColors.text),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: DashboardMock.searchHint,
                hintStyle: _ts(12, FontWeight.w400, AppColors.textMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentRow extends StatelessWidget {
  final RegisteredStudent student;
  const _StudentRow({required this.student});

  @override
  Widget build(BuildContext context) {
    final inn = student.checkedIn;
    return Container(
      height: 65,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _ts(14, FontWeight.w600, AppColors.text),
                ),
                const SizedBox(height: 6),
                Text(
                  DashboardMock.idLine(student.studentId),
                  style: _ts(11, FontWeight.w400, AppColors.textMuted),
                ),
              ],
            ),
          ),
          Container(
            height: 25,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: inn ? AppColors.successTint : AppColors.dangerTint,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              inn ? DashboardMock.checkedInLabel : DashboardMock.absentLabel,
              style: _ts(
                10,
                FontWeight.w600,
                inn ? AppColors.success : AppColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
