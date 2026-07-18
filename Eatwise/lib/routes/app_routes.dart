import 'package:get/get.dart';
import '../screens/home_screen.dart';
import '../screens/landing_screen.dart';
import '../screens/signin_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/basic_info_screen.dart';
import '../screens/tutorial_screen.dart';
import '../main.dart';

class AppRoutes {
  AppRoutes._();

  static const initial = '/';
  static const home = '/home';
  static const landing = '/landing';
  static const signIn = '/signin';
  static const signUp = '/signup';
  static const basicInfo = '/basic-info';
  static const tutorial = '/tutorial';

  static final pages = <GetPage>[
    GetPage(name: initial, page: () => const AuthWrapper()),
    GetPage(name: home, page: () => HomeScreen()),
    GetPage(name: landing, page: () => LandingPage()),
    GetPage(name: signIn, page: () => SignInScreen()),
    GetPage(name: signUp, page: () => SignUpScreen()),
    GetPage(name: basicInfo, page: () => BasicInfoScreen()),
    GetPage(name: tutorial, page: () => const TutorialScreen()),
  ];
}
