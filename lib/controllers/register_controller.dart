import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import '../../routes/app_routes.dart';

/// Handles doctor registration.
class RegisterController extends GetxController {
  final isLoading             = false.obs;
  final currentStep           = 0.obs;      // Multi-step form (0, 1)

  // Text controllers (disposed in onClose)
  final fullNameCtrl        = TextEditingController();
  final emailCtrl           = TextEditingController();
  final phoneCtrl           = TextEditingController();
  final passwordCtrl        = TextEditingController();
  final dobCtrl             = TextEditingController();
  final experienceCtrl      = TextEditingController();
  final clinicAddressCtrl   = TextEditingController();
  final idProofNumberCtrl   = TextEditingController();

  // Observables
  final selectedGender         = 'male'.obs;
  final homeVisitAvailable     = true.obs;
  final clinicVisitAvailable   = true.obs;
  final agreedToTerms          = false.obs;

  // Default Availability Observables
  final selectedDays = <String>[].obs;
  final startTime = Rx<TimeOfDay?>(null);
  final endTime = Rx<TimeOfDay?>(null);

  // File Observables
  final profileImg = Rx<PlatformFile?>(null);
  final degreeCertificate = Rx<PlatformFile?>(null);
  final idProofFile = Rx<PlatformFile?>(null);
  final licenseCertificate = Rx<PlatformFile?>(null);

  @override
  void onClose() {
    fullNameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    passwordCtrl.dispose();
    dobCtrl.dispose();
    experienceCtrl.dispose();
    clinicAddressCtrl.dispose();
    idProofNumberCtrl.dispose();
    super.onClose();
  }

  void nextStep() {
    if (currentStep.value < 1) currentStep.value++;
  }

  void prevStep() {
    if (currentStep.value > 0) currentStep.value--;
  }

  void selectGender(String s) => selectedGender.value = s;
  void toggleTerms()        => agreedToTerms.value = !agreedToTerms.value;

  void toggleDay(String day) {
    if (selectedDays.contains(day)) {
      selectedDays.remove(day);
    } else {
      selectedDays.add(day);
    }
  }

  Future<void> pickFile(String type) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (result != null && result.files.isNotEmpty) {
      PlatformFile file = result.files.single;

      if (type == 'profile_img') profileImg.value = file;
      else if (type == 'degree_certificate') degreeCertificate.value = file;
      else if (type == 'id_proof_file') idProofFile.value = file;
      else if (type == 'license_certificate') licenseCertificate.value = file;
    }
  }

  // ── Submit Registration ─────────────────────────────────────
  Future<void> submit() async {
    if (!agreedToTerms.value) {
      Get.snackbar('Terms Required',
        'Please accept Terms & Conditions to continue.',
        snackPosition: SnackPosition.BOTTOM);
      return;
    }

    isLoading.value = true;
    try {
      // final url = Uri.parse('https://physiotherapy.infoharry.in/api/users');
      final url = Uri.parse('http://apis.aideepseek.uk/api/users');
      final request = http.MultipartRequest('POST', url);
      
      request.headers.addAll({
        'Accept': 'application/json',
      });

      request.fields['role'] = 'doctor';
      request.fields['name'] = fullNameCtrl.text.trim();
      request.fields['email'] = emailCtrl.text.trim();
      request.fields['phone'] = phoneCtrl.text.trim();
      request.fields['password'] = passwordCtrl.text.trim();
      request.fields['dob'] = dobCtrl.text.trim();
      request.fields['gender'] = selectedGender.value;
      request.fields['experience'] = "${experienceCtrl.text.trim()} years";
      request.fields['clinic_address'] = clinicAddressCtrl.text.trim();
      request.fields['home_visit_available'] = homeVisitAvailable.value ? '1' : '0';
      request.fields['clinic_visit_available'] = clinicVisitAvailable.value ? '1' : '0';
      request.fields['id_proof_number'] = idProofNumberCtrl.text.trim();

      if (selectedDays.isNotEmpty) {
        request.fields['available_days'] = selectedDays.join(',');
      }
      if (startTime.value != null) {
        final h = startTime.value!.hour.toString().padLeft(2, '0');
        final m = startTime.value!.minute.toString().padLeft(2, '0');
        request.fields['start_time'] = '$h:$m';
      }
      if (endTime.value != null) {
        final h = endTime.value!.hour.toString().padLeft(2, '0');
        final m = endTime.value!.minute.toString().padLeft(2, '0');
        request.fields['end_time'] = '$h:$m';
      }

      // Helper method to safely add files only if they haven't been unexpectedly cleared by the system
      Future<bool> addFileSafely(String field, String path) async {
        if (!await File(path).exists()) {
          Get.snackbar('File Missing', 'A selected file was cleared from the system cache. Please re-select the $field file.',
            snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 4));
          return false;
        }
        request.files.add(await http.MultipartFile.fromPath(field, path));
        return true;
      }

      if (profileImg.value != null && profileImg.value!.path != null) {
        if (!await addFileSafely('profile_img', profileImg.value!.path!)) return;
      }
      if (degreeCertificate.value != null && degreeCertificate.value!.path != null) {
        if (!await addFileSafely('degree_certificate', degreeCertificate.value!.path!)) return;
      }
      if (idProofFile.value != null && idProofFile.value!.path != null) {
        if (!await addFileSafely('id_proof_file', idProofFile.value!.path!)) return;
      }
      if (licenseCertificate.value != null && licenseCertificate.value!.path != null) {
        if (!await addFileSafely('license_certificate', licenseCertificate.value!.path!)) return;
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final respData = jsonDecode(response.body);
      print("api responce: ${respData}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (respData['status'] == true) {
          Get.snackbar('Success', respData['message'] ?? 'Registration successful',
            snackPosition: SnackPosition.BOTTOM);
          Get.offAllNamed(AppRoutes.approvalStatus, arguments: {'status': 'pending'});
        } else {
          Get.snackbar('Registration Failed', respData['message'] ?? 'Please try again.',
            snackPosition: SnackPosition.BOTTOM);
        }
      } else {
        Get.snackbar('Error', 'Failed to register. Server returned ${response.statusCode}',
          snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Registration Failed', 'Network error. Please try again.',
        snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }
}
