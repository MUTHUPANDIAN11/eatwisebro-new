/// Single source of truth for all UI strings, messages and labels.
/// No screen should have raw string literals for user-visible text.
class AppStrings {
  AppStrings._();

  // ─── App ─────────────────────────────────────────────────────────────────
  static const String appName = 'EatWisely Bro';
  static const String tagline = 'Ayurvedic food wisdom';
  static const String companyName = 'Alagu Tech Solutions';
  static const String designedBy = 'Designed and developed by';

  // ─── Auth: Landing ────────────────────────────────────────────────────────
  static const String getStarted = 'Get Started';

  // ─── Auth: Sign In ────────────────────────────────────────────────────────
  static const String signIn = 'Sign In';
  static const String welcomeBack = 'Welcome Back!';
  static const String loginSubtitle = 'Please log in to continue.';
  static const String emailHint = 'Email Address';
  static const String passwordHint = 'Password';
  static const String forgotPassword = 'Forgot Password?';
  static const String logIn = 'Log In';
  static const String continueAsGuest = 'Continue as Guest';
  static const String noAccount = "Don't have an account? ";
  static const String signUp = 'Sign Up';
  static const String termsPrivacy = 'Terms & Privacy Policy';

  // ─── Auth: Sign Up ────────────────────────────────────────────────────────
  static const String createAccount = 'Create Account';
  static const String signUpSubtitle = 'Sign up to get started!';
  static const String fullNameHint = 'Full Name';
  static const String confirmPasswordHint = 'Confirm Password';
  static const String agreeToTermsPart1 = 'I agree to the ';
  static const String termsAndConditions = 'Terms and Conditions';
  static const String alreadyHaveAccount = 'Already have an account? ';
  static const String privacyNotice =
      'By continuing, you agree to our Privacy Policy and Terms.';

  // ─── Validation messages ─────────────────────────────────────────────────
  static const String fillAllFields = 'Please fill in all fields';
  static const String enterName = 'Please enter your name';
  static const String enterEmail = 'Please enter your email';
  static const String enterValidEmail = 'Please enter a valid email address';
  static const String passwordMinLength = 'Password must be at least 6 characters';
  static const String passwordsNoMatch = 'Passwords do not match';
  static const String agreeToTermsRequired = 'Please agree to the Terms and Conditions';
  static const String enterEmailFirst = 'Please enter your email address first';

  // ─── Auth: Messages ──────────────────────────────────────────────────────
  static const String resetEmailSent = 'Password reset email sent! Check your inbox.';
  static const String resetEmailFailed = 'Failed to send reset email: ';
  static const String welcomeBackMsg = 'Welcome back to EatWisely Bro!';
  static const String signInFailed = 'Sign in failed';
  static const String signInFailedWith = 'Sign in failed: ';
  static const String welcomeGuest = 'Welcome Guest to EatWisely Bro!';
  static const String guestSignInFailed = 'Guest sign in failed';
  static const String signupFailed = 'Signup Failed';
  static const String signupFailedWith = 'Signup failed: ';
  static const String welcomeGuestFull = 'Welcome Guest!';
  static const String guestExplore = 'You can explore EatWisely Bro as a guest';
  static const String guestAccessFailed = 'Guest Access Failed';
  static const String anErrorOccurred = 'An error occurred';
  static const String anErrorOccurredDuringSingnup = 'An error occurred during signup';
  static const String guestAccessFailedWith = 'Guest access failed: ';

  // ─── Basic Info ──────────────────────────────────────────────────────────
  static const String aboutYou = 'About You';
  static const String letsKnowYou = "Let's get to know you";
  static const String basicInfoDescription =
      'This information helps us personalize your Ayurvedic recommendations accurately.';
  static const String identity = 'Identity';
  static const String bodyMetrics = 'Body Metrics';
  static const String male = 'Male';
  static const String female = 'Female';
  static const String other = 'Other';
  static const String dateOfBirth = 'Date of Birth';
  static const String height = 'Height';
  static const String weight = 'Weight';
  static const String cancel = 'Cancel';
  static const String done = 'Done';
  static const String continueBtn = 'Continue';
  static const String saveChanges = 'Save Changes';

  // ─── Home ─────────────────────────────────────────────────────────────────
  static const String hello = 'Hello,';
  static const String guest = 'Guest';
  static const String yourDoshaType = 'Your Dosha Type';
  static const String balancedConstitution = 'Balanced Constitution';
  static const String dominantSuffix = ' Dominant';
  static const String foodCategories = 'Food Categories';
  static const String exploreAyurvedicFoods = 'Explore ayurvedic foods';
  static const String readDisclaimer = 'Read Disclaimer';
  static const String unlockDoshaProfile = 'Unlock Your Dosha Profile';
  static const String discoverYourDosha = 'Discover Your Dosha';
  static const String startAssessment = 'Start Assessment';
  static const String signUpToStart = 'Sign Up to Start';
  static const String guestDoshaMsg =
      'Sign up to take the Dosha assessment and get personalized Ayurvedic recommendations.';
  static const String authDoshaMsg =
      'Take a quick assessment to get personalized food recommendations based on Ayurveda.';

  // ─── Navigation / Common ─────────────────────────────────────────────────
  static const String viewProfile = 'View Profile';
  static const String manageAccount = 'Manage your account settings';
  static const String signOut = 'Sign Out';
  static const String logoutFromAccount = 'Logout from your account';
  static const String areYouSure = 'Are you sure?';
  static const String disclaimer = 'Disclaimer';

  // ─── Dosha names ─────────────────────────────────────────────────────────
  static const String vata = 'Vata';
  static const String pitta = 'Pitta';
  static const String kapha = 'Kapha';
  static const String vataEmoji = '💨';
  static const String pittaEmoji = '🔥';
  static const String kaphaEmoji = '🌱';

  // ─── More Screen ─────────────────────────────────────────────────────────
  static const String settings = 'Settings';
  static const String about = 'About';
  static const String faq = 'FAQ';
  static const String contactUs = 'Contact Us';
  static const String shareApp = 'Share App';
  static const String privacyPolicy = 'Privacy Policy';
  static const String termsOfService = 'Terms of Service';
  static const String logout = 'Logout';

  // ─── Compare ─────────────────────────────────────────────────────────────
  static const String compareTitle = 'Food Comparison';
  static const String food1Hint = 'Enter first food';
  static const String food2Hint = 'Enter second food';
  static const String compare = 'Compare';
  static const String compatible = 'Compatible';
  static const String incompatible = 'Incompatible';

  // ─── Errors & States ─────────────────────────────────────────────────────
  static const String loadingMsg = 'Loading...';
  static const String noDataMsg = 'No data available';
  static const String retryBtn = 'Retry';
  static const String errorTitle = 'Error';
  static const String ok = 'OK';
}
