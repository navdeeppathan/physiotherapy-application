import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Splash screen shown on app launch.
/// Auto-navigates to login after animation.
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    // Navigate after splash animation completes
    await Future.delayed(const Duration(seconds: 2));

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token != null && token.isNotEmpty) {
      final userDataString = prefs.getString('user_data');
      if (userDataString != null && userDataString.isNotEmpty) {
        try {
          final userData = jsonDecode(userDataString);
          final userStatus = userData['status'];

          if (userStatus == 'pending') {
            Get.offAllNamed(AppRoutes.approvalStatus, arguments: {'status': 'pending'});
          } else if (userStatus == 'rejected') {
            Get.offAllNamed(AppRoutes.approvalStatus, arguments: {'status': 'rejected'});
          } else {
            Get.offAllNamed(AppRoutes.mainShell);
          }
          return; // Exit here to prevent default navigation to Login
        } catch (e) {
          // If JSON is malformed, fall back to login string
        }
      }
    }

    // Default route
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.heroGrad),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Container(
                  // height: 90,
                  decoration: BoxDecoration(
                    color: Colors.white/*.withOpacity(0.15)*/,
                    shape: BoxShape.rectangle,
                    border: Border.all(color: Colors.white.withOpacity(0.3), width: 2,),borderRadius: BorderRadius.circular(5)
                  ),
                  child: /*const Icon(Icons.medical_services_rounded,
                      color: Colors.white, size: 44)*/
                  Image.asset("assets/logo.png",
                       fit: BoxFit.cover),
                )
                    .animate()
                    .scale(
                      begin: const Offset(0.4, 0.4),
                      end: const Offset(1, 1),
                      curve: Curves.elasticOut,
                      duration: 900.ms,
                    )
                    .fadeIn(duration: 600.ms),

                const SizedBox(height: 24),

                /*Text(
                  'MedPro',
                  style: GoogleFonts.dmSans(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 400.ms, duration: 600.ms)
                    .slideY(begin: 0.3, end: 0),*/

                const SizedBox(height: 6),

                Text(
                  'Doctor Management Platform',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.75),
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ).animate().fadeIn(delay: 700.ms, duration: 500.ms),

                const SizedBox(height: 60),

                // Loading indicator
                SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ).animate().fadeIn(delay: 1000.ms, duration: 400.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
