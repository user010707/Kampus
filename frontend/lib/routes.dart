import 'package:material_ui/material_ui.dart';

import 'screens/auth/club_signup_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/auth/reset_password_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/student_signup_screen.dart';
import 'screens/check_in/check_in_invalid_screen.dart';
import 'screens/check_in/check_in_success_screen.dart';
import 'screens/check_in/check_in_used_screen.dart';
import 'screens/check_in/registered_students_screen.dart';
import 'screens/check_in/scanner_screen.dart';
import 'screens/clubs/club_details_screen.dart';
import 'screens/clubs/club_profile_screen.dart';
import 'screens/clubs/clubs_screen.dart';
import 'screens/dashboard/attendance_report_screen.dart';
import 'screens/dashboard/club_dashboard_screen.dart';
import 'screens/discovery/discover_screen.dart';
import 'screens/discovery/event_details_screen.dart';
import 'screens/discovery/filter_events_screen.dart';
import 'screens/discovery/search_results_screen.dart';
import 'screens/manage_events/create_event_screen.dart';
import 'screens/manage_events/delete_event_screen.dart';
import 'screens/manage_events/edit_event_screen.dart';
import 'screens/manage_events/manage_events_screen.dart';
import 'screens/profile/change_password_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/profile/settings_screen.dart';
import 'screens/registration/cancel_registration_screen.dart';
import 'screens/registration/my_events_screen.dart';
import 'screens/registration/ticket_screen.dart';

/// Route names. Use these with Navigator.pushNamed.
abstract final class Routes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const studentSignup = '/signup/student';
  static const clubSignup = '/signup/club';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const discover = '/discover';
  static const search = '/search';
  static const savedEvents = '/saved';
  static const filter = '/filter';
  static const event = '/event';
  static const myEvents = '/my-events';
  static const ticket = '/ticket';
  static const cancelRegistration = '/cancel-registration';
  static const clubs = '/clubs';
  static const club = '/club';
  static const profile = '/profile';
  static const settings = '/settings';
  static const editProfile = '/profile/edit';
  static const changePassword = '/settings/password';
  static const clubOverview = '/club/overview';
  static const clubProfile = '/club/profile';
  static const createEvent = '/club/events/create';
  static const editEvent = '/club/events/edit';
  static const manageEvents = '/club/events';
  static const deleteEvent = '/club/events/delete';
  static const scanner = '/club/scanner';
  static const checkInSuccess = '/club/check-in/success';
  static const checkInInvalid = '/club/check-in/invalid';
  static const checkInUsed = '/club/check-in/used';
  static const reports = '/club/reports';
  static const students = '/club/students';
}

/// One named route for every screen in the project.
final Map<String, WidgetBuilder> appRoutes = {
  Routes.splash: (_) => const SplashScreen(),
  Routes.onboarding: (_) => const OnboardingScreen(),
  Routes.login: (_) => const LoginScreen(),
  Routes.studentSignup: (_) => const StudentSignupScreen(),
  Routes.clubSignup: (_) => const ClubSignupScreen(),
  Routes.forgotPassword: (_) => const ForgotPasswordScreen(),
  Routes.resetPassword: (_) => const ResetPasswordScreen(),
  Routes.discover: (_) => const DiscoverScreen(),
  Routes.search: (_) => const SearchResultsScreen(),
  Routes.savedEvents: (_) => const SearchResultsScreen(saved: true),
  Routes.filter: (_) => const FilterEventsScreen(),
  Routes.event: (_) => const EventDetailsScreen(),
  Routes.myEvents: (_) => const MyEventsScreen(),
  Routes.ticket: (_) => const TicketScreen(),
  Routes.cancelRegistration: (_) => const CancelRegistrationScreen(),
  Routes.clubs: (_) => const ClubsScreen(),
  Routes.club: (_) => const ClubDetailsScreen(),
  Routes.profile: (_) => const ProfileScreen(),
  Routes.settings: (_) => const SettingsScreen(),
  Routes.editProfile: (_) => const EditProfileScreen(),
  Routes.changePassword: (_) => const ChangePasswordScreen(),
  Routes.clubOverview: (_) => const ClubDashboardScreen(),
  Routes.clubProfile: (_) => const ClubProfileScreen(),
  Routes.createEvent: (_) => const CreateEventScreen(),
  Routes.editEvent: (_) => const EditEventScreen(),
  Routes.manageEvents: (_) => const ManageEventsScreen(),
  Routes.deleteEvent: (_) => const DeleteEventScreen(),
  Routes.scanner: (_) => const ScannerScreen(),
  Routes.checkInSuccess: (_) => const CheckInSuccessScreen(),
  Routes.checkInInvalid: (_) => const CheckInInvalidScreen(),
  Routes.checkInUsed: (_) => const CheckInUsedScreen(),
  Routes.reports: (_) => const AttendanceReportScreen(),
  Routes.students: (_) => const RegisteredStudentsScreen(),
};
