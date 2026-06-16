import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/dashboard_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import '../dashboard/dashboard_tab.dart';
import '../slots/slots_tab.dart';
import '../appointments/appointments_tab.dart';
import '../profile/profile_tab.dart';
import '../subscription/subscription_plan_tab.dart';
import '../wallet/wallet_tab.dart';

/// Main navigation shell — contains bottom nav and drawer.
/// All 4 tabs share this scaffold.
class MainShellView extends GetView<DashboardController> {
  const MainShellView({super.key});

  @override
  Widget build(BuildContext context) {
    final doctor = controller.doctor;

    return Obx(() {
      final doc = doctor.value;
      final initials = doc?.initials ?? 'DR';
      final name = doc?.fullName ?? 'Doctor';
      final spec = doc?.specialization ?? '';

      return SafeArea(
        child: Scaffold(
          // ── Custom Drawer ──────────────────────────────────
          drawer: MedProDrawer(
            doctorName: name,
            specialization: spec,
            initials: initials,
            onLogout: _showLogoutDialog,
            onPrivacy: () => Get.toNamed(AppRoutes.privacyPolicy),
            onTerms:   () => Get.toNamed(AppRoutes.terms),
            onDisclaimer: () => Get.toNamed(AppRoutes.disclaimer),
          ),
        
          // ── Custom AppBar ──────────────────────────────────
          appBar: MedProAppBar(
            title: name,
            subtitle: controller.greeting,
            initials: initials,
            onAvatarTap: () => controller.changeTab(4),
            /*onNotificationTap: () {
              Get.snackbar('Notifications',
                'You have 3 new notifications.',
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 2));
            },*/
          ),
        
          // ── Body (tab content) ─────────────────────────────
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOutCubic,
            child: IndexedStack(
              key: ValueKey(controller.currentNavIndex.value),
              index: controller.currentNavIndex.value,
              children: const [
                // DashboardTab(),
                AppointmentsTab(),
                SlotsTab(),
                SubscriptionPlanTab(),
                WalletTab(),
                ProfileTab(),
              ],
            ),
          ),
        
          // ── Custom Bottom Nav ──────────────────────────────
          bottomNavigationBar: MedProBottomNav(
            currentIndex: controller.currentNavIndex.value,
            onTap: controller.changeTab,
          ),
        ),
      );
    });
  }

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        title: const Text('Sign Out'),
        content: const Text(
          'Are you sure you want to sign out of your account?',
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              AuthController.performLogout();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
