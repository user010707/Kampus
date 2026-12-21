import 'package:flutter/material.dart';

import '../../data/mock/dashboard_mock.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

TextStyle _ts(double size, FontWeight w, Color c) =>
    TextStyle(fontSize: size, fontWeight: w, color: c, height: 1.2);

/// Page 31: registered students.
/// Chips filter the five listed students, search filters by name or ID.
/// The counts and "Showing 5 of 248" never change. Export and Load more do nothing.
class RegisteredStudentsScreen extends StatefulWidget {
  const RegisteredStudentsScreen({super.key});

  @override
  State<RegisteredStudentsScreen> createState() =>
      _RegisteredStudentsScreenState();
}

class _RegisteredStudentsScreenState extends State<RegisteredStudentsScreen> {
  int _filter = 0; // 0 all, 1 checked in, 2 absent
  String _query = '';

  List<MockStudent> get _visible {
    final q = _query.trim().toLowerCase();
    return DashboardMock.students.where((s) {
      if (_filter == 1 && !s.checkedIn) return false;
      if (_filter == 2 && s.checkedIn) return false;
      if (q.isEmpty) return true;
      return s.name.toLowerCase().contains(q) || s.id.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final students = _visible;
    return AppPage(
      title: DashboardMock.studentsTitle,
      trailing: Text(DashboardMock.export,
          style: _ts(12, FontWeight.w600, AppColors.primary)),
      // The design highlights "Events" on this page.
      bottomBar: const ClubNavBar(index: 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          Text(DashboardMock.eventName,
              style: _ts(18, FontWeight.w700, AppColors.text)),
          const SizedBox(height: 18),
          _summary(),
          const SizedBox(height: 16),
          _search(),
          const SizedBox(height: 16),
          Row(children: [
            AppChip('All students',
                selected: _filter == 0,
                small: true,
                onTap: () => setState(() => _filter = 0)),
            const SizedBox(width: 10),
            AppChip('Checked in',
                selected: _filter == 1,
                small: true,
                onTap: () => setState(() => _filter = 1)),
            const SizedBox(width: 10),
            AppChip('Absent',
                selected: _filter == 2,
                small: true,
                onTap: () => setState(() => _filter = 2)),
          ]),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(DashboardMock.studentListTitle,
                  style: _ts(17, FontWeight.w600, AppColors.text)),
              Text(DashboardMock.showing,
                  style: _ts(11, FontWeight.w600, AppColors.primary)),
            ],
          ),
          const SizedBox(height: 19),
          for (final s in students) ...[
            _StudentRow(student: s),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 1),
          Center(
            child: Text(DashboardMock.loadMore,
                style: _ts(12, FontWeight.w600, AppColors.primary)),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _summary() {
    Widget stat(String value, String label) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: _ts(24, FontWeight.w700, AppColors.primaryDark)),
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
          SizedBox(width: 108, child: stat('248', 'Registered')),
          SizedBox(width: 107, child: stat('198', 'Checked in')),
          Expanded(child: stat('50', 'Absent')),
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
          AppIcon('search', size: 18, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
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
  final MockStudent student;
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
                Text(student.name,
                    style: _ts(14, FontWeight.w600, AppColors.text)),
                const SizedBox(height: 6),
                Text('ID ${student.id}',
                    style: _ts(11, FontWeight.w400, AppColors.textMuted)),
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
              inn ? 'Checked in' : 'Absent',
              style: _ts(10, FontWeight.w600,
                  inn ? AppColors.success : AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}
