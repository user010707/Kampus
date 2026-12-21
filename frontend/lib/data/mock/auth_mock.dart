// Fixed text of the authentication, profile and settings screens.
// The user's own data comes from the API (lib/services).

abstract final class AuthMock {
  // Splash (page 2)
  static const logo = 'campusly.';
  static const tagline = 'Your campus. Your people.';

  // Onboarding (page 3)
  static const onboardingImage = 'onboarding_friends.jpg';
  static const onboardingTitle = 'Make more of\nyour campus life.';
  static const onboardingBody =
      'Discover events, meet your people, and turn\ncampus moments into memories.';
  static const onboardingDots = '●  ○  ○';
  static const getStarted = 'Get started';
  static const haveAccount = 'I already have an account';

  // Log in (page 4)
  static const loginTitle = 'Welcome back';
  static const loginSubtitle = 'Your next campus moment is waiting.';
  static const emailLabel = 'University email';
  static const emailHint = 'you@university.edu';
  static const passwordLabel = 'Password';
  static const passwordHint = 'Enter your password';
  static const show = 'Show';
  static const forgotPassword = 'Forgot password?';
  static const logIn = 'Log in';
  static const orContinueWith = 'or continue with';
  static const sso = 'University single sign-on';
  static const newToCampusly = 'New to Campusly?  Create an account';
  static const loginBannerTitle = 'Made for your university community';
  static const loginBannerBody = 'Use your university email to get connected.';

  // Sign-up (pages 5 and 6)
  static const signupTabs = ['Student', 'Club representative'];
  static const studentTitle = 'Find your campus\ncommunity';
  static const studentSubtitle =
      'A few details, a whole world of possibilities.';
  static const clubTitle = 'Bring your club together';
  static const clubSubtitle =
      'Create a representative account to host great\nevents.';
  static const fullNameLabel = 'Full name';
  static const fullNameHint = 'e.g. Alex Morgan';
  static const studentIdLabel = 'Student ID';
  static const studentIdHint = 'e.g. 202601248';
  static const universityLabel = 'University';
  static const universityHint = 'Select your university';
  static const clubNameLabel = 'Club name';
  static const clubNameHint = 'e.g. Innovation Society';
  static const roleLabel = 'Your role';
  static const roleHint = 'Select your role';
  static const roles = ['President', 'Vice president', 'Event coordinator'];
  static const newPasswordHint = 'Create a strong password';
  static const passwordRule = 'Use at least 8 characters, with a number.';
  static const clubReviewNote =
      'Club accounts are reviewed by your university.';
  static const createStudentAccount = 'Create student account';
  static const requestClubAccount = 'Request club account';
  static const terms =
      'By continuing, you agree to our Terms of Service\nand Privacy Policy.';

  // Forgot password (page 7)
  static const forgotIcon = '↗';
  static const forgotTitle = 'Forgot your password?';
  static const forgotBody =
      'No worries. We’ll send you a link to get back into\nyour Campusly account.';
  static const sendResetLink = 'Send reset link';
  static const backToLogin = 'Back to log in';
  static const inboxTitle = 'Check your university inbox';
  static const inboxBody =
      'The link expires in 30 minutes. If you don’t see it,\ncheck your spam folder.';

  // Profile (page 18)
  static const profileTitle = 'My profile';
  static const edit = 'Edit';
  static const roleStudent = 'Student';
  static const roleClub = 'Club representative';
  static const attendedLabel = 'Attended';
  static const upcomingLabel = 'Upcoming';
  static const followingLabel = 'Following';
  static const essentials = 'Your campus essentials';
  static const myEvents = 'My events';
  static const savedEvents = 'Saved events';
  static const followingClubs = 'Following clubs';
  static const settings = 'Settings';
  static const profileFooter = 'Campusly · Made for campus life';

  // Settings (page 19)
  static const account = 'Account';
  static const personalInformation = 'Personal information';
  static const universityAndId = 'University & student ID';
  static const passwordSecurity = 'Password & security';
  static const preferences = 'Preferences';
  static const eventReminders = 'Event reminders';
  static const eventRemindersBody = 'A heads-up before your next event';
  static const notificationPreferences = 'Notification preferences';
  static const support = 'Support';
  static const helpSupport = 'Help & support';
  static const privacyTerms = 'Privacy & terms';
  static const logOut = 'Log out';
  static const version = 'Campusly 1.0.0';

  // Edit profile (no Figma page yet)
  static const editProfileTitle = 'Edit profile';
  static const saveChanges = 'Save changes';
  static const profileSaved = 'Profile updated';

  // Change password (no Figma page yet)
  static const changePasswordTitle = 'Change password';
  static const currentPasswordLabel = 'Current password';
  static const currentPasswordHint = 'Your password now';
  static const newPasswordLabel = 'New password';
  static const passwordRuleHint = 'At least 8 characters, with a number';
  static const confirmPasswordLabel = 'Confirm new password';
  static const confirmPasswordHint = 'Type it again';
  static const updatePassword = 'Update password';
  static const passwordsDontMatch = 'The new passwords don’t match';

  // Reset password (no Figma page yet)
  static const haveResetCode = 'I already have a reset link';
  static const resetTitle = 'Set a new password';
  static const resetBody =
      'Paste the link from the reset email (or just the code\nafter token=), then choose a new password.';
  static const resetCodeLabel = 'Reset link or code';
  static const resetCodeHint = 'kampus://reset-password?token=...';
  static const resetCodeMissing = 'Paste the link from the reset email';
}
