import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class LoginView extends GetView<AuthController> {
  LoginView({super.key});
  final formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            children: [
              // ── Hero Header ─────────────────────────────────────
              Container(
                width: double.infinity,
                height: size.height * 0.36,
                decoration: const BoxDecoration(
                  gradient: AppColors.heroGrad,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(AppRadius.xxl * 1.5),
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        // width: 76,
                        // height: 76,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.white, width: 2),
                          borderRadius: BorderRadius.circular(20)
                        ),
                        child:  Image.asset("assets/logo.png",width: 150,),

                      ).animate()
                        .scale(begin: const Offset(0.5, 0.5), end: const Offset(1, 1),
                               curve: Curves.elasticOut, duration: 800.ms),

                      const SizedBox(height: 16),
                     /* Text('MedPro', style: GoogleFonts.dmSans(
                        fontSize: 28, fontWeight: FontWeight.w800,
                        color: Colors.white, letterSpacing: 1,
                      )).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),*/

                      Text('Doctor Management Platform',
                        style: GoogleFonts.dmSans(
                          fontSize: 12, color: Colors.white.withOpacity(0.75),
                        )).animate().fadeIn(delay: 350.ms),
                    ],
                  ),
                ),
              ),

              // ── Form ────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome', style: GoogleFonts.dmSans(
                        fontSize: 24, fontWeight: FontWeight.w800,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      )).animate().fadeIn(delay: 400.ms).slideX(begin: -0.1),

                      const SizedBox(height: 4),
                      Text('Sign in to your doctor account',
                        style: GoogleFonts.dmSans(fontSize: 13,
                          color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
                      ).animate().fadeIn(delay: 500.ms),

                      const SizedBox(height: 28),

                      // Email
                      Obx(() => MedTextField(
                        label: 'Email Address',
                        hint: 'doctor@example.com',
                        keyboardType: TextInputType.emailAddress,
                        prefix: const Icon(Icons.alternate_email_rounded, size: 20),
                        controller: controller.emailCtrl,
                        readOnly: controller.otpSent.value,
                        suffix: controller.otpSent.value 
                            ? IconButton(icon: const Icon(Icons.edit, size: 18), onPressed: () {
                                controller.otpSent.value = false;
                                controller.otpCtrl.clear();
                              }) 
                            : null,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Email is required';
                          if (!GetUtils.isEmail(v)) return 'Enter a valid email';
                          return null;
                        },
                      )).animate().fadeIn(delay: 550.ms).slideY(begin: 0.1),

                      // OTP Field (Animated entry)
                      Obx(() => AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: controller.otpSent.value ? Column(
                          children: [
                            const SizedBox(height: 16),
                            MedTextField(
                              label: 'One-Time Password (OTP)',
                              hint: '123456',
                              controller: controller.otpCtrl,
                              keyboardType: TextInputType.number,
                              prefix: const Icon(Icons.password_rounded, size: 20),
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'OTP is required';
                                if (v.length < 4) return 'Invalid OTP';
                                return null;
                              },
                            ).animate().fadeIn().slideY(begin: 0.1),
                          ],
                        ) : const SizedBox.shrink(),
                      )),

                      const SizedBox(height: 24),

                      // Login / Send OTP button
                      Obx(() => GradientButton(
                        label: controller.otpSent.value ? 'Verify & Sign In' : 'Send OTP',
                        isLoading: controller.isLoading.value,
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            if (controller.otpSent.value) {
                              controller.verifyOtpAndLogin();
                            } else {
                              controller.sendOtp();
                            }
                          }
                        },
                      )).animate().fadeIn(delay: 750.ms),

                      const SizedBox(height: 20),

                      // Divider
                      Row(children: [
                        Expanded(child: Divider(
                          color: isDark ? AppColors.borderDark : AppColors.borderLight,
                        )),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('or', style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                          )),
                        ),
                        Expanded(child: Divider(
                          color: isDark ? AppColors.borderDark : AppColors.borderLight,
                        )),
                      ]),

                      const SizedBox(height: 20),

                      // Register
                      OutlinedButton(
                        onPressed: controller.goToRegister,
                        child: const Text('Register as a Doctor'),
                      ).animate().fadeIn(delay: 850.ms),

                      const SizedBox(height: 28),

                      // Legal links
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _LegalLink('Privacy Policy', controller.goToPrivacy),
                          Text(' · ',
                            style: TextStyle(
                              color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                            )),
                          _LegalLink('Terms & Conditions', controller.goToTerms),
                          Text(' · ',
                            style: TextStyle(
                              color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                            )),
                          _LegalLink('Disclaimer', controller.goToDisclaimer),
                        ],
                      ).animate().fadeIn(delay: 950.ms),

                      const SizedBox(height: 16),

                      // Demo hint
                 /*     Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.info.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(color: AppColors.info.withOpacity(0.25)),
                        ),
                        child: Row(children: [
                          const Icon(Icons.info_outline_rounded,
                              color: AppColors.info, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Demo: use any email to access dashboard, '
                              '"pending@demo.com" for approval screen.',
                              style: GoogleFonts.dmSans(
                                fontSize: 11, color: AppColors.info.withOpacity(0.9),
                              ),
                            ),
                          ),
                        ]),
                      ).animate().fadeIn(delay: 1000.ms),*/

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegalLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _LegalLink(this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(label,
        style: GoogleFonts.dmSans(
          fontSize: 11, color: AppColors.tealMid, fontWeight: FontWeight.w600,
        )),
    );
  }
}
