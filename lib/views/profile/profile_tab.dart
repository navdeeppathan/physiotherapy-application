import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/feature_controllers.dart';
import '../../models/app_models.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class ProfileTab extends GetView<ProfileController> {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      if (controller.isLoading.value) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            const ShimmerCard(height: 120),
            const SizedBox(height: 20),
            ...List.generate(4, (i) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ShimmerCard(height: 56))),
          ]),
        );
      }

      final doc = controller.doctor.value;
      if (doc == null) return const SizedBox.shrink();

      return Form(
        key: formKey,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          children: [
            // ── Profile Header ─────────────────────────────────
            _ProfileHeader(doc: doc),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => Get.toNamed(AppRoutes.doctorProfile),
              icon: const Icon(Icons.remove_red_eye_outlined, size: 18),
              label: const Text('View Public Profile'),
            ).animate().fadeIn(delay: 150.ms),
            const SizedBox(height: 24),

            // ── Availability toggle ─────────────────────────────
            // _AvailabilityCard(),
            // const SizedBox(height: 20),

            // ── Edit form ──────────────────────────────────────
            SectionHeader(title: 'Edit Profile')
                .animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 14),

            MedTextField(
              label: 'Full Name',
              controller: controller.nameCtrl,
              prefix: const Icon(Icons.person_outline_rounded, size: 20),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ).animate().fadeIn(delay: 250.ms),
            const SizedBox(height: 12),

            // Email (read-only)
            MedTextField(
              label: 'Email',
              hint: doc.email,
              readOnly: true,
              prefix: const Icon(Icons.alternate_email_rounded, size: 20),
              suffix: const Padding(
                padding: EdgeInsets.all(12),
                child: Icon(Icons.lock_outline_rounded, size: 16,
                    color: AppColors.textSecLight),
              ),
            ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 4),
            Text('Email cannot be changed.',
              style: GoogleFonts.dmSans(fontSize: 10,
                color: isDark ? AppColors.textSecDark : AppColors.textSecLight)),

            const SizedBox(height: 12),

            MedTextField(
              label: 'Phone',
              controller: controller.phoneCtrl,
              keyboardType: TextInputType.phone,
              prefix: const Icon(Icons.phone_outlined, size: 20),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ).animate().fadeIn(delay: 350.ms),
            const SizedBox(height: 12),

            // Specialization selection
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Specialization', style: GoogleFonts.dmSans(
                  fontSize: 13, fontWeight: FontWeight.w500,
                  color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                )),
                const SizedBox(height: 6),
                Obx(() => DropdownButtonFormField<String>(
                  value: controller.selectedSpec.value.isEmpty
                      ? null : controller.selectedSpec.value,
                  hint: const Text('Select specialization'),
                  dropdownColor: isDark ? AppColors.cardDark : Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  items: [
                    'Physiotherapist',
                    'Sports Rehab Specialist',
                    'Cardiovascular Rehab',
                    'Neurological Rehab',
                    'Pediatric Rehab',
                    'Orthopedic Specialist'
                  ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) { if (v != null) controller.selectedSpec.value = v; },
                  validator: (v) => v == null ? 'Please select specialization' : null,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.medical_services_outlined, size: 20),
                  ),
                  style: GoogleFonts.dmSans(fontSize: 14,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                )),
              ],
            ).animate().fadeIn(delay: 370.ms),
            const SizedBox(height: 12),

            Row(children: [
              Expanded(child: MedTextField(
                label: 'Experience (yrs)',
                controller: controller.expCtrl,
                keyboardType: TextInputType.number,
                prefix: const Icon(Icons.work_history_outlined, size: 20),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ).animate().fadeIn(delay: 380.ms)),
              const SizedBox(width: 12),
              Expanded(child: MedTextField(
                label: 'Fee (INR)',
                controller: controller.feeCtrl,
                keyboardType: TextInputType.number,
                prefix: const Icon(Icons.currency_rupee_rounded, size: 20),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ).animate().fadeIn(delay: 400.ms)),
            ]),
            const SizedBox(height: 12),

            MedTextField(
              label: 'Bio',
              controller: controller.bioCtrl,
              maxLines: 3,
              prefix: const Icon(Icons.notes_rounded, size: 20),
            ).animate().fadeIn(delay: 420.ms),

            const SizedBox(height: 20),

            Obx(() => GradientButton(
              label: 'Save Changes',
              icon: Icons.check_rounded,
              isLoading: controller.isSaving.value,
              onPressed: () => controller.saveProfile(formKey),
            )).animate().fadeIn(delay: 450.ms),

            const SizedBox(height: 28),
            const Divider(),
            const SizedBox(height: 16),

            // ── Settings & Legal ───────────────────────────────
            SectionHeader(title: 'Settings & Legal')
                .animate().fadeIn(delay: 500.ms),
            const SizedBox(height: 12),

            _SettingTile(
              icon: Icons.account_circle_outlined,
              label: 'PROFILE',
              onTap: () => Get.toNamed(AppRoutes.doctorProfile),
              delay: 510,
            ),
            _SettingTile(
              icon: Icons.privacy_tip_outlined,
              label: 'Privacy Policy',
              onTap: () => Get.toNamed(AppRoutes.privacyPolicy),
              delay: 540,
            ),
            _SettingTile(
              icon: Icons.article_outlined,
              label: 'Terms & Conditions',
              onTap: () => Get.toNamed(AppRoutes.terms),
              delay: 570,
            ),
            _SettingTile(
              icon: Icons.medical_information_outlined,
              label: 'Medical Disclaimer',
              onTap: () => Get.toNamed(AppRoutes.disclaimer),
              delay: 600,
            ),
            /*_SettingTile(
              icon: Icons.star_outline_rounded,
              label: 'Rate the App',
              onTap: () {}, // TODO: launch store URL
              delay: 640,
            ),*/

            const SizedBox(height: 24),

            // ── Logout ─────────────────────────────────────────
            _LogoutButton().animate().fadeIn(delay: 680.ms),

            const SizedBox(height: 16),

            // App version
            Center(child: Text('Book My Rehab v1.0.0  •  © 2026 Book My Rehab Inc.',
              style: GoogleFonts.dmSans(fontSize: 10,
                color: isDark ? AppColors.textSecDark : AppColors.textSecLight))),
          ],
        ),
      );
    });
  }
}

class _ProfileHeader extends StatelessWidget {
  final DoctorModel doc;
  const _ProfileHeader({required this.doc});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassCard(
      gradient: const LinearGradient(
        // colors: [Color(0xFF0D7377), Color(0xFF1565C0)],
        colors: [Color(0xFF0D47A1), Color(0xFF4FC3F7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderColor: Colors.white.withOpacity(0.1),
      padding: const EdgeInsets.all(20),
      child: Row(children: [
        // Avatar with camera
        Stack(
          children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                gradient: AppColors.warmGrad,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: AppShadows.glow(AppColors.tealLight),
              ),
              child: Center(child: Text(doc.initials,
                style: GoogleFonts.dmSans(fontSize: 24, fontWeight: FontWeight.w800,
                  color: Colors.white))),
            ),
            Positioned(bottom: 0, right: 0,
              child: Container(
                width: 26, height: 26,
                decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.camera_alt_rounded,
                    color: AppColors.tealDeep, size: 14),
              )),
          ],
        ),
        const SizedBox(width: 16),

        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(doc.fullName, style: GoogleFonts.dmSans(
              fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 3),
            Text(doc.specialization, style: GoogleFonts.dmSans(
              fontSize: 12, color: Colors.white.withOpacity(0.8),
              fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            Row(children: [
              _ProfileBadge('⭐ ${doc.rating}'),
              const SizedBox(width: 6),
              _ProfileBadge('${doc.totalPatients} patients'),
            ]),
          ],
        )),
      ]),
    ).animate().fadeIn(duration: 500.ms)
      .slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic);
  }
}

class _ProfileBadge extends StatelessWidget {
  final String label;
  const _ProfileBadge(this.label);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.15),
      borderRadius: BorderRadius.circular(AppRadius.full),
    ),
    child: Text(label, style: GoogleFonts.dmSans(
      fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white)),
  );
}

class _AvailabilityCard extends GetView<ProfileController> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final options = [
      (AvailabilityStatus.online, 'Online', Icons.circle, AppColors.success),
      (AvailabilityStatus.busy, 'Busy', Icons.remove_circle_outline, AppColors.warning),
      (AvailabilityStatus.offline, 'Offline', Icons.cancel_outlined, AppColors.error),
    ];

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Availability Status', style: GoogleFonts.dmSans(
          fontSize: 13, fontWeight: FontWeight.w700,
          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
        const SizedBox(height: 12),
        Obx(() => Row(
          children: options.map((o) {
            final isSelected = controller.availability.value == o.$1;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => controller.setAvailability(o.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? o.$4.withOpacity(0.12) : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(
                        color: isSelected ? o.$4 : (isDark ? AppColors.borderDark : AppColors.borderLight),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(o.$3, color: o.$4, size: 18),
                      const SizedBox(height: 3),
                      Text(o.$2, style: GoogleFonts.dmSans(
                        fontSize: 10, fontWeight: FontWeight.w700, color: o.$4)),
                    ]),
                  ),
                ),
              ),
            );
          }).toList(),
        )),
      ]),
    ).animate().fadeIn(delay: 100.ms);
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int delay;

  const _SettingTile({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
            child: Row(children: [
              Icon(icon, size: 20,
                  color: isDark ? AppColors.textSecDark : AppColors.tealDeep),
              const SizedBox(width: 14),
              Expanded(child: Text(label, style: GoogleFonts.dmSans(
                fontSize: 14, fontWeight: FontWeight.w500,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight))),
              Icon(Icons.chevron_right_rounded, size: 18,
                  color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
            ]),
          ),
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay), duration: 350.ms)
      .slideX(begin: 0.03, end: 0);
  }
}

class _LogoutButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.dialog(AlertDialog(
          title: const Text('Sign Out'),
          content: const Text('Are you sure you want to sign out?'),
          actions: [
            TextButton(onPressed: Get.back, child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                Get.back();
                AuthController.performLogout();
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Sign Out'),
            ),
          ],
        ));
      },
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.06),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.error.withOpacity(0.3)),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.logout_rounded, color: AppColors.error, size: 18),
          const SizedBox(width: 10),
          Text('Sign Out', style: GoogleFonts.dmSans(
            fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.error)),
        ]),
      ),
    );
  }
}
