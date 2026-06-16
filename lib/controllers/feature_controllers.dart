import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../models/app_models.dart';
// ─────────────────────────────────────────────────────────────
//  APPOINTMENTS CONTROLLER
// ─────────────────────────────────────────────────────────────

class AppointmentsController extends GetxController {
  final isLoading    = false.obs;
  final selectedTab  = 0.obs; // 0=newRequest, 1=upcoming, 2=completed, 3=cancelled
  final _all         = <AppointmentModel>[].obs;

  List<AppointmentModel> get filtered {
    switch (selectedTab.value) {
      // case 0: return _all.where((a) => a.status == AppointmentStatus.newRequest).toList();
      case 0: return _all.where((a) => a.status == AppointmentStatus.upcoming).toList();
      case 1: return _all.where((a) => a.status == AppointmentStatus.completed).toList();
      case 2: return _all.where((a) => a.status == AppointmentStatus.shifted).toList();
      default: return _all;
    }
  }

  int countOf(AppointmentStatus s) => _all.where((a) => a.status == s).length;

  @override
  void onInit() {
    super.onInit();
    loadAppointments();
  }

  Future<void> loadAppointments() async {
    isLoading.value = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final urls = [
        Uri.parse('http://apis.aideepseek.uk/api/doctor/appointments/upcoming'),
        Uri.parse('http://apis.aideepseek.uk/api/doctor/appointments/completed'),
        Uri.parse('http://apis.aideepseek.uk/api/doctor/appointments/shifted'),
      ];

      final responses = await Future.wait(urls.map((url) => http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      )));

      final List<AppointmentModel> loaded = [];

      for (int i = 0; i < responses.length; i++) {
        final response = responses[i];
        if (response.statusCode == 200 || response.statusCode == 201) {
          final respData = jsonDecode(response.body);
          if (respData['status'] == true) {
            final List data = respData['data'] ?? [];

            for (var aptData in data) {
              final pName = aptData['patient_name']?.toString() ?? 'Unknown';
              final pAge = int.tryParse(aptData['patient_age']?.toString() ?? '0') ?? 0;
              final pGender = aptData['patient_gender']?.toString() ?? 'N/A';
              final pId = aptData['patient_id']?.toString() ?? '';

              final patient = PatientModel(
                id: pId,
                name: pName,
                age: pAge,
                gender: pGender,
              );

              final aptDate = DateTime.tryParse(aptData['appointment_date'].toString()) ?? DateTime.now();
              
              final stParts = aptData['start_time'].toString().split(':');
              final etParts = aptData['end_time'].toString().split(':');
              final sTime = TimeOfDay(hour: int.parse(stParts[0]), minute: int.parse(stParts[1]));
              final eTime = TimeOfDay(hour: int.parse(etParts[0]), minute: int.parse(etParts[1]));

              AppointmentStatus aptStatus = AppointmentStatus.upcoming;
              if (i == 0) aptStatus = AppointmentStatus.upcoming;
              else if (i == 1) aptStatus = AppointmentStatus.completed;
              else if (i == 2) aptStatus = AppointmentStatus.shifted;

              loaded.add(AppointmentModel(
                id: aptData['id'].toString(),
                patient: patient,
                appointmentDate: aptDate,
                startTime: sTime,
                endTime: eTime,
                status: aptStatus,
                notes: aptData['problem_description'],
                fee: 0.0,
                type: 'in-person',
              ));
            }
          }
        }
      }

      _all.assignAll(loaded);
    } catch (e) {
      Get.snackbar('Error', 'Network error. Please try again.', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateAppointmentAction(String id, String action) async {
    final index = _all.indexWhere((a) => a.id == id);
    if (index == -1) return;
    
    final prevStatus = _all[index].status;
    AppointmentStatus newStatus = prevStatus;
    
    if (action == 'accept') {
      newStatus = AppointmentStatus.upcoming;
    } else if (action == 'reject') {
      newStatus = AppointmentStatus.shifted;
    }
    
    // Optimistic UI update
    _all[index] = _all[index].copyWith(status: newStatus);
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      // final url = Uri.parse('https://physiotherapy.infoharry.in/api/doctor/appointments/$id/action');
      final url = Uri.parse('http://apis.aideepseek.uk/api/doctor/appointments/$id/action');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "action": action
        }),
      );

      final respData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (respData['status'] == true) {
          Get.snackbar('Success', respData['message'] ?? 'Appointment $action successfully',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 2));
          // It's a good idea to reload completely since there can be other state changes from server
          loadAppointments();
        } else {
          // Revert on API logic failure
          _all[index] = _all[index].copyWith(status: prevStatus);
          Get.snackbar('Error', respData['message'] ?? 'Failed to $action appointment.',
            snackPosition: SnackPosition.BOTTOM);
        }
      } else {
        // Revert on error
        _all[index] = _all[index].copyWith(status: prevStatus);
        Get.snackbar('Error', 'Failed to $action appointment. Server returned ${response.statusCode}',
          snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      // Revert on exception
      _all[index] = _all[index].copyWith(status: prevStatus);
      Get.snackbar('Error', 'Network error. Please try again.',
        snackPosition: SnackPosition.BOTTOM);
    }
  }

  void setTab(int i) => selectedTab.value = i;
}

// ─────────────────────────────────────────────────────────────
//  SLOTS CONTROLLER
// ─────────────────────────────────────────────────────────────

class SlotsController extends GetxController {
  final isLoading       = false.obs;
  final slots           = <SlotModel>[].obs;
  final focusedDay      = DateTime.now().obs;
  final selectedDay     = DateTime.now().obs;
  final selectedDate    = Rxn<DateTime>();
  final selectedStart   = Rxn<TimeOfDay>();
  final selectedEnd     = Rxn<TimeOfDay>();

  List<SlotModel> get slotsForSelectedDay {
    final d = selectedDay.value;
    return slots.where((s) =>
      s.date.year == d.year &&
      s.date.month == d.month &&
      s.date.day == d.day
    ).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadSlots();
  }

  Future<void> loadSlots() async {
    isLoading.value = true;
    try {
      final date = selectedDay.value;
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final formattedDate = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      // final url = Uri.parse('https://physiotherapy.infoharry.in/api/doctor/availability/slots?available_date=$formattedDate');
      final url = Uri.parse('http://apis.aideepseek.uk/api/doctor/availability/slots?available_date=$formattedDate');

      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final respData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        slots.clear();
        if (respData['status'] == true) {
          final data = respData['data'];
          if (data != null && data['time_slots'] != null) {
            final List timeSlots = data['time_slots'];
            for (var slotData in timeSlots) {
              final stParts = slotData['start_time'].toString().split(':');
              final etParts = slotData['end_time'].toString().split(':');
              slots.add(SlotModel(
                id: slotData['id'].toString(),
                date: date,
                startTime: TimeOfDay(hour: int.parse(stParts[0]), minute: int.parse(stParts[1])),
                endTime: TimeOfDay(hour: int.parse(etParts[0]), minute: int.parse(etParts[1])),
                isBooked: slotData['is_booked'] == true || slotData['is_booked'] == 1,
              ));
            }
          }
        }
      } else {
        slots.clear();
        Get.snackbar('Error', 'Server returned ${response.statusCode}', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      slots.clear();
      Get.snackbar('Error', 'Network error. Please try again.', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  void onDaySelected(DateTime day, DateTime focused) {
    if (selectedDay.value != day) {
      selectedDay.value  = day;
      focusedDay.value   = focused;
      loadSlots();
    }
  }

  Future<void> pickStart(BuildContext ctx) async {
    final t = await showTimePicker(
      context: ctx,
      initialTime: selectedStart.value ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (t != null) selectedStart.value = t;
  }

  Future<void> pickEnd(BuildContext ctx) async {
    final t = await showTimePicker(
      context: ctx,
      initialTime: selectedEnd.value ?? const TimeOfDay(hour: 9, minute: 30),
    );
    if (t != null) selectedEnd.value = t;
  }

  Future<void> pickDate(BuildContext ctx) async {
    final DateTime? picked = await showDatePicker(
      context: ctx,
      initialDate: selectedDate.value ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      selectedDate.value = picked;
    }
  }

  String formatTime(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    final p = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $p';
  }

  Future<void> addSlot() async {
    final d = selectedDate.value;
    final s = selectedStart.value;
    final e = selectedEnd.value;

    if (d == null || s == null || e == null) {
      Get.snackbar('Incomplete', 'Please select date, start and end time.',
        snackPosition: SnackPosition.BOTTOM);
      return;
    }

    // Validate end after start
    final startMins = s.hour * 60 + s.minute;
    final endMins   = e.hour * 60 + e.minute;
    if (endMins <= startMins) {
      Get.snackbar('Invalid Time', 'End time must be after start time.',
        snackPosition: SnackPosition.BOTTOM);
      return;
    }

    isLoading.value = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      // final url = Uri.parse('https://physiotherapy.infoharry.in/api/doctor/availability');
      final url = Uri.parse('http://apis.aideepseek.uk/api/doctor/availability');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "available_date": "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}",
          "start_time": "${s.hour.toString().padLeft(2, '0')}:${s.minute.toString().padLeft(2, '0')}",
          "end_time": "${e.hour.toString().padLeft(2, '0')}:${e.minute.toString().padLeft(2, '0')}",
        }),
      );

      final respData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (respData['status'] == true) {
          final data = respData['data'];
          if (data != null && data['time_slots'] != null) {
            final List timeSlots = data['time_slots'];
            for (var slotData in timeSlots) {
              final stParts = slotData['start_time'].toString().split(':');
              final etParts = slotData['end_time'].toString().split(':');
              slots.add(SlotModel(
                id: slotData['id'].toString(),
                date: d,
                startTime: TimeOfDay(hour: int.parse(stParts[0]), minute: int.parse(stParts[1])),
                endTime: TimeOfDay(hour: int.parse(etParts[0]), minute: int.parse(etParts[1])),
                isBooked: slotData['is_booked'] == true || slotData['is_booked'] == 1,
              ));
            }
          }

          selectedStart.value = null;
          selectedEnd.value   = null;
          Get.back(); // Close bottom sheet
          Get.snackbar('✓ Slot Added', respData['message'] ?? 'New availability slot created.',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 2));
        } else {
          Get.snackbar('Error', respData['message'] ?? 'Failed to add slot.',
            snackPosition: SnackPosition.BOTTOM);
        }
      } else {
        Get.snackbar('Error', 'Failed to add slot. Server returned ${response.statusCode}',
          snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Error', 'Network error. Please try again.',
        snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteSlot(String id) async {
    final slotIndex = slots.indexWhere((s) => s.id == id);
    if (slotIndex == -1) return;
    final slotToRestore = slots[slotIndex];

    // Optimistic delete to support Dismissible UI behavior without flickering
    slots.removeAt(slotIndex);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      // final url = Uri.parse('https://physiotherapy.infoharry.in/api/doctor/time-slots/$id');
      final url = Uri.parse('http://apis.aideepseek.uk/api/doctor/time-slots/$id');
      final response = await http.delete(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final respData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (respData['status'] == true) {
          Get.snackbar('✓ Slot Removed', respData['message'] ?? 'Slot deleted successfully',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 2));
        } else {
          slots.insert(slotIndex, slotToRestore);
          Get.snackbar('Error', respData['message'] ?? 'Failed to delete slot.',
            snackPosition: SnackPosition.BOTTOM);
        }
      } else {
        slots.insert(slotIndex, slotToRestore);
        Get.snackbar('Error', 'Failed to delete slot. Server returned ${response.statusCode}',
          snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      slots.insert(slotIndex, slotToRestore);
      Get.snackbar('Error', 'Network error. Please try again.',
        snackPosition: SnackPosition.BOTTOM);
    }
  }
}

// ─────────────────────────────────────────────────────────────
//  PROFILE CONTROLLER
// ─────────────────────────────────────────────────────────────

class ProfileController extends GetxController {
  final isLoading     = false.obs;
  final isSaving      = false.obs;
  final doctor        = Rxn<DoctorModel>();
  final selectedSpec  = ''.obs;
  final availability  = AvailabilityStatus.online.obs;

  final nameCtrl       = TextEditingController();
  final phoneCtrl      = TextEditingController();
  final feeCtrl        = TextEditingController();
  final bioCtrl        = TextEditingController();
  final expCtrl        = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    feeCtrl.dispose();
    bioCtrl.dispose();
    expCtrl.dispose();
    super.onClose();
  }

  Future<void> loadProfile() async {
    isLoading.value = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataStr = prefs.getString('user_data');
      if (userDataStr != null && userDataStr.isNotEmpty) {
        final d = DoctorModel.fromJson(jsonDecode(userDataStr));
        doctor.value        = d;
        selectedSpec.value  = d.specialization;
        availability.value  = d.availabilityStatus;
        nameCtrl.text       = d.fullName;
        phoneCtrl.text      = d.phone;
        feeCtrl.text        = d.consultationFee.toStringAsFixed(0);
        bioCtrl.text        = d.bio ?? '';
        expCtrl.text        = d.experienceYears.toString();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load profile data', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  void setAvailability(AvailabilityStatus s) => availability.value = s;

  Future<void> saveProfile(GlobalKey<FormState> formKey) async {
    if (!formKey.currentState!.validate()) return;
    isSaving.value = true;
    await Future.delayed(const Duration(seconds: 1));
    // TODO: PUT /profile API integration
    final updatedDoctor = doctor.value!.copyWith(
      fullName: nameCtrl.text.trim(),
      phone: phoneCtrl.text.trim(),
      specialization: selectedSpec.value.trim(),
      consultationFee: double.tryParse(feeCtrl.text) ?? doctor.value!.consultationFee,
      bio: bioCtrl.text.trim(),
      experienceYears: int.tryParse(expCtrl.text) ?? doctor.value!.experienceYears,
      availabilityStatus: availability.value,
    );
    
    doctor.value = updatedDoctor;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(updatedDoctor.toJson()));
    } catch (e) {
      // Failed to persist, but local state is updated
    }

    isSaving.value = false;
    Get.snackbar('Profile Updated', 'Your changes have been saved.',
      snackPosition: SnackPosition.BOTTOM);
  }
}

// ─────────────────────────────────────────────────────────────
//  SUBSCRIPTION CONTROLLER
// ─────────────────────────────────────────────────────────────

class SubscriptionController extends GetxController {
  final isLoading = true.obs;
  final plans = <SubscriptionPlanModel>[].obs;
  final userSubscription = Rxn<UserSubscriptionModel>();
  final selectedTab = 0.obs; // 0 = All Plans, 1 = Active Plan
  final subscribingPlanId = (-1).obs;

  late Razorpay _razorpay;

  @override
  void onInit() {
    super.onInit();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    loadPlans();
  }

  @override
  void onClose() {
    _razorpay.clear();
    super.onClose();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    // Payment is successful, complete the subscription via API
    await _completeSubscription();
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    subscribingPlanId.value = -1;
    Get.snackbar('Error', 'Payment Failed: ${response.message}', snackPosition: SnackPosition.BOTTOM);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    Get.snackbar('Wallet', 'External Wallet selected: ${response.walletName}', snackPosition: SnackPosition.BOTTOM);
  }

  void setTab(int i) => selectedTab.value = i;

  Future<void> loadPlans() async {
    isLoading.value = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      
      // Get user_id from stored user_data
      String userId = '';
      final userDataStr = prefs.getString('user_data');
      if (userDataStr != null && userDataStr.isNotEmpty) {
        final Map<String, dynamic> userData = jsonDecode(userDataStr);
        userId = userData['id']?.toString() ?? '';
      }

      // final url = Uri.parse('https://physiotherapy.infoharry.in/api/plans${userId.isNotEmpty ? '?user_id=$userId' : ''}');
      final url = Uri.parse('http://apis.aideepseek.uk/api/plans${userId.isNotEmpty ? '?user_id=$userId' : ''}');
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final respData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        plans.clear();
        userSubscription.value = null; // reset
        if (respData['status'] == true && respData['data'] != null) {
          final dataWrapper = respData['data'];
          if (dataWrapper['status'] == true && dataWrapper['data'] != null) {
            final List items = dataWrapper['data'];
            plans.assignAll(items.map((e) => SubscriptionPlanModel.fromJson(e)).toList());
          }
          
          if (dataWrapper['user_subscription'] != null) {
            userSubscription.value = UserSubscriptionModel.fromJson(dataWrapper['user_subscription']);
          }
        }
      } else {
        Get.snackbar('Error', 'Failed to load plans. Server returned ${response.statusCode}', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Error', 'Network error. Please try again.', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> subscribeToPlan(int planId) async {
    subscribingPlanId.value = planId;
    try {
      final plan = plans.firstWhere((p) => p.id == planId);
      final price = double.tryParse(plan.price) ?? 0.0;
      final amountInPaise = (price * 100).toInt();

      final prefs = await SharedPreferences.getInstance();
      String userName = '';
      String userPhone = '';
      String userEmail = '';
      
      final userDataStr = prefs.getString('user_data');
      if (userDataStr != null && userDataStr.isNotEmpty) {
        final Map<String, dynamic> userData = jsonDecode(userDataStr);
        userName = userData['name']?.toString() ?? 'User';
        userPhone = userData['phone']?.toString() ?? '';
        userEmail = userData['email']?.toString() ?? 'test@example.com';
      }

      var options = {
        'key': 'rzp_test_Ssi9FpzElLv5j0 ', // MUST BE A VALID RAZORPAY KEY
        'amount': amountInPaise < 100 ? 100 : amountInPaise, // Amount must be >= 1 INR (100 paise)
        'name': 'Subscription Plan',
        'description': plan.name,
        'prefill': {
          'contact': userPhone.isNotEmpty ? userPhone : '9999999999',
          'email': userEmail.isNotEmpty ? userEmail : 'test@example.com',
        }
      };

      _razorpay.open(options);
    } catch (e) {
      subscribingPlanId.value = -1;
      Get.snackbar('Error', 'Failed to initiate payment: $e', snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> _completeSubscription() async {
    final planId = subscribingPlanId.value;
    if (planId == -1) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      
      // Get user_id from stored user_data
      String userId = '';
      final userDataStr = prefs.getString('user_data');
      if (userDataStr != null && userDataStr.isNotEmpty) {
        final Map<String, dynamic> userData = jsonDecode(userDataStr);
        userId = userData['id']?.toString() ?? '';
      }

      // final url = Uri.parse('https://physiotherapy.infoharry.in/api/subscribe');
      final url = Uri.parse('http://apis.aideepseek.uk/api/subscribe');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "plan_id": planId,
          "user_id": int.tryParse(userId) ?? 0,
        }),
      );

      final respData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (respData['status'] == true) {
          Get.snackbar('Success', respData['message'] ?? 'Subscription created successfully', snackPosition: SnackPosition.BOTTOM);
          // Reload plans to get the updated subscription status
          await loadPlans();
          setTab(1); // Switch to Active Plan tab
        } else {
          Get.snackbar('Error', respData['message'] ?? 'Failed to subscribe', snackPosition: SnackPosition.BOTTOM);
        }
      } else {
        Get.snackbar('Error', 'Subscription failed. Server returned ${response.statusCode}', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Error', 'Network error. Please try again.', snackPosition: SnackPosition.BOTTOM);
    } finally {
      subscribingPlanId.value = -1;
    }
  }
}

// ─────────────────────────────────────────────────────────────
//  WALLET CONTROLLER
// ─────────────────────────────────────────────────────────────

class WalletController extends GetxController {
  final isLoading = true.obs;
  final balance = 0.0.obs;
  final currency = 'INR'.obs;
  
  final isHistoryLoading = true.obs;
  final history = <dynamic>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchWalletAndHistory();
  }

  Future<void> fetchWalletAndHistory() async {
    isLoading.value = true;
    isHistoryLoading.value = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      
      String userId = '';
      final userDataStr = prefs.getString('user_data');
      if (userDataStr != null && userDataStr.isNotEmpty) {
        final Map<String, dynamic> userData = jsonDecode(userDataStr);
        userId = userData['id']?.toString() ?? '';
      }

      if (userId.isEmpty) {
        isLoading.value = false;
        isHistoryLoading.value = false;
        return;
      }

      // Concurrently fetch wallet and history
      await Future.wait([
        _fetchBalance(userId, token),
        _fetchHistory(userId, token),
      ]);
    } catch (e) {
      Get.snackbar('Error', 'Network error. Please try again.', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
      isHistoryLoading.value = false;
    }
  }

  Future<void> _fetchBalance(String userId, String token) async {
    try {
      // final url = Uri.parse('https://physiotherapy.infoharry.in/api/doctor/$userId/wallet');
      final url = Uri.parse('http://apis.aideepseek.uk/api/doctor/$userId/wallet');
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final respData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (respData['status'] == true && respData['data'] != null) {
          final data = respData['data'];
          balance.value = double.tryParse(data['balance']?.toString() ?? '0.0') ?? 0.0;
          currency.value = data['currency']?.toString() ?? 'INR';
        }
      }
    } catch (e) {
      debugPrint("Error fetching balance: $e");
    }
  }

  Future<void> _fetchHistory(String userId, String token) async {
    try {
      // final url = Uri.parse('https://physiotherapy.infoharry.in/api/doctor/payment-history/$userId');
      final url = Uri.parse('http://apis.aideepseek.uk/api/doctor/payment-history/$userId');
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final respData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (respData['status'] == true && respData['data'] != null) {
          final List fetchedData = respData['data'];
          history.assignAll(fetchedData);
        }
      }
    } catch (e) {
      debugPrint("Error fetching history: $e");
    }
  }
}
