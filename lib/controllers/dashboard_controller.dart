import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/app_models.dart';
/// Controls dashboard data and navigation shell state.
class DashboardController extends GetxController {
  final isLoading           = false.obs;
  final currentNavIndex     = 0.obs;
  final doctor              = Rxn<DoctorModel>();
  final todayAppointments   = <AppointmentModel>[].obs;
  final upcomingAppointments = <AppointmentModel>[].obs;
  final earnings            = Rxn<EarningsModel>();

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  /// Loads all dashboard data. Replace with API calls.
  Future<void> loadDashboard() async {
    isLoading.value = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataStr = prefs.getString('user_data');
      if (userDataStr != null && userDataStr.isNotEmpty) {
        doctor.value = DoctorModel.fromJson(jsonDecode(userDataStr));
      }

      earnings.value = const EarningsModel(
        todayEarnings: 0,
        weeklyEarnings: 0,
        monthlyEarnings: 0,
        totalEarnings: 0,
        completedAppointments: 0,
      );

      // Assuming AppointmentsController gets the actual appointments from API, 
      // we can clear the dummy data for now or fetch it if needed.
      todayAppointments.clear();
      upcomingAppointments.clear();
    } finally {
      isLoading.value = false;
    }
  }

  void changeTab(int index) => currentNavIndex.value = index;

  String get greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }
}
