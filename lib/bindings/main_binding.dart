import 'package:get/get.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/feature_controllers.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {

    /// Dashboard
    Get.lazyPut<DashboardController>(
          () => DashboardController(),
      fenix: true,
    );

    /// Appointments Tab
    Get.lazyPut<AppointmentsController>(
          () => AppointmentsController(),
      fenix: true,
    );

    /// Slots Tab
    Get.lazyPut<SlotsController>(
          () => SlotsController(),
      fenix: true,
    );

    /// Profile Tab
    Get.lazyPut<ProfileController>(
          () => ProfileController(),
      fenix: true,
    );
  }
}