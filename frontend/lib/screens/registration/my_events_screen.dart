import 'package:material_ui/material_ui.dart';

import '../../data/mock/registration_mock.dart';
import '../../data/models/event.dart';
import '../../data/models/registration.dart';
import '../../routes.dart';
import '../../services/api_client.dart';
import '../../services/registrations_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/messages.dart';

/// Pages 12 (Upcoming) and 13 (Past). Each tab loads
/// `GET /registrations/mine?when=...`. The list reloads after coming back
/// from the ticket or from cancelling.
class MyEventsScreen extends StatefulWidget {
  const MyEventsScreen({super.key});

  @override
  State<MyEventsScreen> createState() => _MyEventsScreenState();
}

class _MyEventsScreenState extends State<MyEventsScreen> {
  int _tab = 0;
  MyEvents? _data;

  // Counts loads, so an answer for a tab that is no longer shown is ignored.
  int _load = 0;

  @override
  void initState() {
    super.initState();
    // After the first frame, so an error message can be shown.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reload();
    });
  }

  Future<void> _reload() async {
    final load = ++_load;
    try {
      final data = await RegistrationsApi.mine(RegistrationMock.tabValues[_tab]);
      if (mounted && load == _load) setState(() => _data = data);
    } on ApiException catch (e) {
      if (mounted && load == _load) showMessage(context, e.message);
    }
  }

  void _selectTab(int index) {
    if (index == _tab) return;
    setState(() {
      _tab = index;
      // No loading state was designed, so the old tab's cards go away first.
      _data = null;
    });
    _reload();
  }

  Future<void> _open(String route, Object argument) async {
    await Navigator.pushNamed(context, route, arguments: argument);
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: RegistrationMock.myEventsTitle,
      bottomBar: const StudentNavBar(index: 1),
      // Material's default text style has a taller line height than the design.
      // An empty style lets Inter use its own.
      child: DefaultTextStyle(
        style: const TextStyle(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 23),
            AppSegmented(
              labels: RegistrationMock.tabs,
              index: _tab,
              onChanged: _selectTab,
            ),
            if (_data != null)
              ...(_tab == 0 ? _upcoming(_data!.items) : _past(_data!)),
          ],
        ),
      ),
    );
  }

  List<Widget> _upcoming(List<MyEventItem> items) {
    if (items.isEmpty) return const [];
    const covers = RegistrationMock.upcomingCovers;
    return [
      const SizedBox(height: 20),
      InfoBanner(
        title: RegistrationMock.upcomingBannerTitle,
        body: RegistrationMock.upcomingBannerBody(
          formatMonthDay(items.first.event.eventDate),
        ),
        titleSize: 17,
        gap: 8.2,
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
        height: 80,
      ),
      const SizedBox(height: 20),
      _NextEventCard(
        item: items.first,
        cover: covers.first,
        onTicket: () =>
            _open(Routes.ticket, items.first.registrationId),
        onCancel: () => _open(Routes.cancelRegistration, items.first),
      ),
      for (var i = 1; i < items.length; i++) ...[
        const SizedBox(height: 20),
        EventTile(
          image: covers[i % covers.length],
          date: formatEventCardDate(items[i].event.eventDate),
          title: items[i].event.title,
          subtitle: RegistrationMock.joined([
            RegistrationMock.confirmed,
            items[i].event.location,
          ]),
          onTap: () => _open(Routes.ticket, items[i].registrationId),
        ),
      ],
    ];
  }

  List<Widget> _past(MyEvents data) {
    const covers = RegistrationMock.pastCovers;
    return [
      const SizedBox(height: 22),
      const AppText(
        RegistrationMock.pastTitle,
        23,
        FontWeight.w700,
        AppColors.text,
      ),
      const SizedBox(height: 24.2),
      const AppText(
        RegistrationMock.pastBody,
        13,
        FontWeight.w400,
        AppColors.textMuted,
      ),
      const SizedBox(height: 2.3),
      for (var i = 0; i < data.items.length; i++) ...[
        const SizedBox(height: 20),
        EventTile(
          image: covers[i % covers.length],
          date: formatEventCardDate(data.items[i].event.eventDate),
          title: data.items[i].event.title,
          subtitle: RegistrationMock.joined([
            data.items[i].attended
                ? RegistrationMock.attended
                : RegistrationMock.missed,
            data.items[i].event.clubName,
          ]),
        ),
      ],
      const SizedBox(height: 20),
      _Stats(attended: data.eventsAttended, explored: data.clubsExplored),
    ];
  }
}

/// The big card for the next event, with the photo and the two actions.
class _NextEventCard extends StatelessWidget {
  const _NextEventCard({
    required this.item,
    required this.cover,
    required this.onTicket,
    required this.onCancel,
  });

  final MyEventItem item;
  final String cover;
  final VoidCallback onTicket;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final event = item.event;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              'assets/images/$cover',
              height: 145,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 13),
          AppText(
            RegistrationMock.bigCardDate(formatShortDateTime(event.eventDate)),
            10,
            FontWeight.w600,
            AppColors.primaryDark,
          ),
          const SizedBox(height: 15.9),
          AppText(event.title, 18, FontWeight.w700, AppColors.text),
          const SizedBox(height: 15.2),
          AppText(
            RegistrationMock.joined([event.location, event.clubName]),
            12,
            FontWeight.w400,
            AppColors.textMuted,
          ),
          const SizedBox(height: 13.5),
          AppButton(RegistrationMock.viewTicket, onPressed: onTicket),
          const SizedBox(height: 13),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onCancel,
            child: const AppText(
              RegistrationMock.cancelRegistration,
              12,
              FontWeight.w500,
              AppColors.textMuted,
              align: TextAlign.center,
            ),
          ),
          const SizedBox(height: 15.5),
        ],
      ),
    );
  }
}

/// The purple box under the Past list.
class _Stats extends StatelessWidget {
  const _Stats({required this.attended, required this.explored});

  final int attended;
  final int explored;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 99),
      padding: const EdgeInsets.fromLTRB(20, 22, 10, 14),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 159,
            child: _stat('$attended', RegistrationMock.eventsAttended),
          ),
          Expanded(child: _stat('$explored', RegistrationMock.clubsExplored)),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppText(value, 27, FontWeight.w700, AppColors.primaryDark),
      const SizedBox(height: 9.3),
      AppText(label, 11, FontWeight.w400, AppColors.primaryDark),
    ],
  );
}
