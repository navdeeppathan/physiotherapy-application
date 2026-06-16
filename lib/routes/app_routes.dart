import 'package:get/get.dart';

import '../bindings/auth_binding.dart';
import '../bindings/main_binding.dart';
import '../bindings/register_binding.dart';
import '../views/auth/login_view.dart';
import '../views/auth/register_view.dart';
import '../views/auth/approval_status_view.dart';
import '../views/auth/splash_view.dart';
import '../views/dashboard/main_shell_view.dart';
import '../views/legal/legal_views.dart';
import '../views/legal/privacy_policy_view.dart';
import '../views/legal/terms_view.dart';
import '../views/legal/disclaimer_view.dart';
import '../views/profile/doctor_profile_view.dart';

/// All named routes for the app.
/// Keep route names as constants to avoid typos.
class AppRoutes {
  static const String splash         = '/';
  static const String login          = '/login';
  static const String register       = '/register';
  static const String approvalStatus = '/approval-status';
  static const String mainShell      = '/home';
  static const String privacyPolicy  = '/privacy-policy';
  static const String terms          = '/terms';
  static const String disclaimer     = '/disclaimer';
  static const String doctorProfile  = '/doctor-profile';

  static List<GetPage> pages = [
    GetPage(
      name: splash,
      page: () => const SplashView(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: login,
      page: () =>  LoginView(),
      binding: AuthBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: register,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 350),
    ),
    GetPage(
      name: approvalStatus,
      page: () => const ApprovalStatusView(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: mainShell,
      page: () => const MainShellView(),
      binding: MainBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 500),
    ),
    GetPage(
      name: privacyPolicy,
      page: () => const PrivacyPolicyView(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: terms,
      page: () => const TermsView(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: disclaimer,
      page: () => const DisclaimerView(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: doctorProfile,
      page: () => const DoctorProfileView(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 350),
    ),
  ];
}
