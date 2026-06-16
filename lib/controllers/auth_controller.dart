import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/app_models.dart';
import '../../routes/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Handles login, logout, and session state.
/// Replace API stubs with actual HTTP calls during integration.
class AuthController extends GetxController {
  final isLoading      = false.obs;
  final otpSent        = false.obs;

  final emailCtrl = TextEditingController();
  final otpCtrl   = TextEditingController();

  String get email => emailCtrl.text.trim();
  String get otp   => otpCtrl.text.trim();

  @override
  void onClose() {
    emailCtrl.dispose();
    otpCtrl.dispose();
    super.onClose();
  }

  // ── Send OTP ─────────────────────────────────────────────────
  Future<void> sendOtp() async {
    if (email.isEmpty || !GetUtils.isEmail(email)) {
      Get.snackbar('Error', 'Please enter a valid email address.', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    isLoading.value = true;
    try {
      // final url = Uri.parse('https://physiotherapy.infoharry.in/api/login');
      final url = Uri.parse('http://apis.aideepseek.uk/api/login');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({"email": email}),
      );

      final respData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (respData['status'] == true) {
          otpSent.value = true;
          Get.snackbar('Success', respData['message'] ?? 'OTP sent to your email', snackPosition: SnackPosition.BOTTOM);
        } else {
          Get.snackbar('Error', respData['message'] ?? 'Failed to send OTP.', snackPosition: SnackPosition.BOTTOM);
        }
      } else {
        Get.snackbar('Error', 'Server error. Please try again.', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Error', 'Network error. Please try again.', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Verify & Login ───────────────────────────────────────────
  Future<void> verifyOtpAndLogin() async {
    if (otp.length < 4) {
      Get.snackbar('Error', 'Please enter a valid OTP.', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    isLoading.value = true;
    try {
      // final url = Uri.parse('https://physiotherapy.infoharry.in/api/verify-otp');
      final url = Uri.parse('http://apis.aideepseek.uk/api/verify-otp');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          "email": email,
          "otp": otp,
        }),
      );

      final respData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (respData['status'] == true) {
          final token = respData['token'];
          final userData = respData['data'];

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', token ?? '');
          await prefs.setString('user_data', jsonEncode(userData ?? {}));

          Get.snackbar('Success', respData['message'] ?? 'Login successful', snackPosition: SnackPosition.BOTTOM);

          final userStatus = userData != null ? userData['status'] : null;

          if (userStatus == 'pending') {
            Get.offAllNamed(AppRoutes.approvalStatus, arguments: {'status': 'pending'});
          } else if (userStatus == 'rejected') {
            Get.offAllNamed(AppRoutes.approvalStatus, arguments: {'status': 'rejected'});
          } else {
            Get.offAllNamed(AppRoutes.mainShell);
          }
        } else {
          Get.snackbar('Login Failed', respData['message'] ?? 'Invalid OTP. Please try again.', snackPosition: SnackPosition.BOTTOM);
        }
      } else {
        Get.snackbar('Error', 'Server error. Please try again.', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Login Failed', 'Network error. Please try again.',
        snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Logout ─────────────────────────────────────────────────
  static Future<void> performLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Clear session tokens, SharedPrefs etc.

    // Delete the existing controller so a fresh instance is created
    // by AuthBinding when the login route loads.
    if (Get.isRegistered<AuthController>()) {
      Get.delete<AuthController>(force: true);
    }

    Get.offAllNamed(AppRoutes.login);
  }

  Future<void> logout() async {
    await performLogout();
  }

  void goToRegister()    => Get.toNamed(AppRoutes.register);
  void goToPrivacy()     => Get.toNamed(AppRoutes.privacyPolicy);
  void goToTerms()       => Get.toNamed(AppRoutes.terms);
  void goToDisclaimer()  => Get.toNamed(AppRoutes.disclaimer);
}
