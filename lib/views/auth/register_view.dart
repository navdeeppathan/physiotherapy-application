import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import '../../controllers/register_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: Get.back,
        ),
        title: const Text('Doctor Registration'),
      ),
      body: Obx(() {
        return Column(
          children: [
            // ── Progress Indicator ───────────────────────────────
            _StepProgress(currentStep: controller.currentStep.value),

            // ── Form Content ─────────────────────────────────────
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.05, 0),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(controller.currentStep.value),
                  child: _buildStep(controller.currentStep.value, isDark, context),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStep(int step, bool isDark, BuildContext context) {
    switch (step) {
      case 0:
        return _PersonalInfoStep(isDark: isDark, context: context);
      case 1:
        return _ProfessionalStep(isDark: isDark);
      default:
        return const SizedBox.shrink();
    }
  }
}

// ── Step Progress Bar ────────────────────────────────────────

class _StepProgress extends StatelessWidget {
  final int currentStep;
  const _StepProgress({required this.currentStep});

  static const labels = ['Personal', 'Professional'];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Row(
        children: labels.asMap().entries.map((e) {
          final isActive   = e.key == currentStep;
          final isComplete = e.key < currentStep;

          return Expanded(
            child: Row(
              children: [
                if (e.key > 0)
                  Expanded(
                    child: Container(
                      height: 2,
                      color: isComplete ? AppColors.tealMid : (isDark ? AppColors.borderDark : AppColors.borderLight),
                    ),
                  ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: (isActive || isComplete) ? AppColors.primaryGrad : null,
                    color: (isActive || isComplete) ? null
                        : (isDark ? AppColors.cardDark : AppColors.bgLight),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: (isActive || isComplete)
                          ? AppColors.tealMid
                          : (isDark ? AppColors.borderDark : AppColors.borderLight),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: isComplete
                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                        : Text(
                            '${e.key + 1}',
                            style: GoogleFonts.dmSans(
                              fontSize: 11, fontWeight: FontWeight.w700,
                              color: isActive ? Colors.white
                                  : (isDark ? AppColors.textSecDark : AppColors.textSecLight),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Step 1: Personal Info ────────────────────────────────────

class _PersonalInfoStep extends GetView<RegisterController> {
  final bool isDark;
  final BuildContext context;
  const _PersonalInfoStep({required this.isDark, required this.context});

  @override
  Widget build(BuildContext buildContext) {
    final formKey = GlobalKey<FormState>();

    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _StepTitle(title: 'Personal Information',
              subtitle: 'Tell us about yourself'),
          const SizedBox(height: 20),

          MedTextField(
            label: 'Full Name',
            hint: 'Dr. Jane Smith',
            controller: controller.fullNameCtrl,
            prefix: const Icon(Icons.person_outline_rounded, size: 20),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
          const SizedBox(height: 14),

          MedTextField(
            label: 'Email Address',
            hint: 'doctor@example.com',
            controller: controller.emailCtrl,
            keyboardType: TextInputType.emailAddress,
            prefix: const Icon(Icons.alternate_email_rounded, size: 20),
            validator: (v) {
              if (v!.isEmpty) return 'Required';
              if (!GetUtils.isEmail(v)) return 'Invalid email';
              return null;
            },
          ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.1),
          const SizedBox(height: 14),

          MedTextField(
            label: 'Phone Number',
            hint: '+1 (555) 000-0000',
            controller: controller.phoneCtrl,
            keyboardType: TextInputType.phone,
            prefix: const Icon(Icons.phone_outlined, size: 20),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
          const SizedBox(height: 14),

          MedTextField(
            label: 'Password',
            hint: '••••••••',
            controller: controller.passwordCtrl,
            obscureText: true,
            prefix: const Icon(Icons.lock_outline_rounded, size: 20),
            validator: (v) => v!.length < 6 ? 'Min 6 chars' : null,
          ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.1),
          const SizedBox(height: 14),

          // Date of Birth
          GestureDetector(
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: DateTime.now().subtract(const Duration(days: 365 * 25)),
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
              );
              if (date != null) {
                final m = date.month.toString().padLeft(2, '0');
                final d = date.day.toString().padLeft(2, '0');
                controller.dobCtrl.text = '${date.year}-$m-$d';
              }
            },
            child: AbsorbPointer(
              child: MedTextField(
                label: 'Date of Birth',
                hint: 'YYYY-MM-DD',
                controller: controller.dobCtrl,
                prefix: const Icon(Icons.calendar_today_rounded, size: 20),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
            ),
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
          const SizedBox(height: 14),

          // Gender Dropdown
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Gender', style: GoogleFonts.dmSans(
                fontSize: 13, fontWeight: FontWeight.w500,
                color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
              )),
              const SizedBox(height: 6),
              Obx(() => DropdownButtonFormField<String>(
                value: controller.selectedGender.value.isEmpty
                    ? null : controller.selectedGender.value,
                hint: const Text('Select gender'),
                dropdownColor: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.md),
                items: ['male', 'female', 'other'].map((s) =>
                  DropdownMenuItem(value: s, child: Text(s.capitalizeFirst ?? s))).toList(),
                onChanged: (v) { if (v != null) controller.selectGender(v); },
                validator: (v) => v == null ? 'Please select gender' : null,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.transgender_rounded, size: 20),
                ),
                style: GoogleFonts.dmSans(fontSize: 14,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
              )),
            ],
          ).animate().fadeIn(delay: 350.ms),
          const SizedBox(height: 14),

          // Profile Image Upload
          _FileUploadField(
            label: 'Profile Image / Photo',
            fileObs: controller.profileImg,
            onTap: () => controller.pickFile('profile_img'),
          ).animate().fadeIn(delay: 380.ms),

          const SizedBox(height: 32),

          GradientButton(
            label: 'Continue',
            icon: Icons.arrow_forward_rounded,
            onPressed: () {
              if (formKey.currentState!.validate()) controller.nextStep();
            },
          ).animate().fadeIn(delay: 400.ms),
        ],
      ),
    );
  }
}

// ── Step 2: Professional Details ─────────────────────────────

class _ProfessionalStep extends GetView<RegisterController> {
  final bool isDark;
  const _ProfessionalStep({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();

    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _StepTitle(title: 'Professional Details',
              subtitle: 'Your medical credentials'),
          const SizedBox(height: 20),

          MedTextField(
            label: 'Experience (years)',
            hint: '5',
            controller: controller.experienceCtrl,
            keyboardType: TextInputType.number,
            prefix: const Icon(Icons.work_history_outlined, size: 20),
            validator: (v) {
              if (v!.isEmpty) return 'Required';
              if (int.tryParse(v) == null) return 'Invalid';
              return null;
            },
          ).animate().fadeIn(delay: 100.ms),
          const SizedBox(height: 14),

          MedTextField(
            label: 'Clinic Address',
            hint: 'Delhi Clinic',
            controller: controller.clinicAddressCtrl,
            prefix: const Icon(Icons.location_on_outlined, size: 20),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ).animate().fadeIn(delay: 150.ms),
          const SizedBox(height: 14),

          MedTextField(
            label: 'ID Proof Number',
            hint: 'ABC123456',
            controller: controller.idProofNumberCtrl,
            prefix: const Icon(Icons.badge_outlined, size: 20),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 14),

          _FileUploadField(
            label: 'ID Proof Document',
            fileObs: controller.idProofFile,
            onTap: () => controller.pickFile('id_proof_file'),
          ).animate().fadeIn(delay: 220.ms),
          const SizedBox(height: 14),

          _FileUploadField(
            label: 'Degree Certificate',
            fileObs: controller.degreeCertificate,
            onTap: () => controller.pickFile('degree_certificate'),
          ).animate().fadeIn(delay: 230.ms),
          const SizedBox(height: 14),

          _FileUploadField(
            label: 'License Certificate',
            fileObs: controller.licenseCertificate,
            onTap: () => controller.pickFile('license_certificate'),
          ).animate().fadeIn(delay: 240.ms),
          const SizedBox(height: 14),

          // Visit Availability Switches
          Obx(() => SwitchListTile(
            title: Text('Home Visit Available', style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w500)),
            value: controller.homeVisitAvailable.value,
            activeColor: AppColors.tealMid,
            onChanged: (val) => controller.homeVisitAvailable.value = val,
            contentPadding: EdgeInsets.zero,
          )).animate().fadeIn(delay: 250.ms),
          
          Obx(() => SwitchListTile(
            title: Text('Clinic Visit Available', style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w500)),
            value: controller.clinicVisitAvailable.value,
            activeColor: AppColors.tealMid,
            onChanged: (val) => controller.clinicVisitAvailable.value = val,
            contentPadding: EdgeInsets.zero,
          )).animate().fadeIn(delay: 300.ms),

          const SizedBox(height: 24),

          // Default Availability Section
          Text('Default Availability', style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.w800,
            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)).animate().fadeIn(delay: 310.ms),
          const SizedBox(height: 12),
          
          Text('Select Days', style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w500,
              color: isDark ? AppColors.textSecDark : AppColors.textSecLight)).animate().fadeIn(delay: 320.ms),
          const SizedBox(height: 8),
          
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'].map((day) {
              return Obx(() {
                final isSelected = controller.selectedDays.contains(day);
                return FilterChip(
                  label: Text(day),
                  selected: isSelected,
                  onSelected: (_) => controller.toggleDay(day),
                  selectedColor: AppColors.tealMid.withOpacity(0.2),
                  checkmarkColor: AppColors.tealMid,
                  showCheckmark: false,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected ? AppColors.tealMid : (isDark ? AppColors.borderDark : AppColors.borderLight),
                    ),
                  ),
                  backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
                  labelStyle: GoogleFonts.dmSans(
                    color: isSelected ? AppColors.tealMid : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                );
              });
            }).toList(),
          ).animate().fadeIn(delay: 330.ms),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: Obx(() => InkWell(
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: controller.startTime.value ?? const TimeOfDay(hour: 9, minute: 0),
                    );
                    if (time != null) controller.startTime.value = time;
                  },
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.bgDark : AppColors.bgLight,
                      border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time_rounded, size: 20, color: AppColors.tealMid),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Start Time', style: GoogleFonts.dmSans(fontSize: 11, color: isDark ? AppColors.textSecDark : AppColors.textSecLight)),
                              Text(
                                controller.startTime.value?.format(context) ?? 'Select',
                                style: GoogleFonts.dmSans(
                                  fontSize: 14,
                                  color: controller.startTime.value != null 
                                      ? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)
                                      : (isDark ? AppColors.textSecDark : AppColors.textSecLight)
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(() => InkWell(
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: controller.endTime.value ?? const TimeOfDay(hour: 17, minute: 0),
                    );
                    if (time != null) controller.endTime.value = time;
                  },
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.bgDark : AppColors.bgLight,
                      border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time_filled_rounded, size: 20, color: AppColors.tealMid),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('End Time', style: GoogleFonts.dmSans(fontSize: 11, color: isDark ? AppColors.textSecDark : AppColors.textSecLight)),
                              Text(
                                controller.endTime.value?.format(context) ?? 'Select',
                                style: GoogleFonts.dmSans(
                                  fontSize: 14,
                                  color: controller.endTime.value != null 
                                      ? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)
                                      : (isDark ? AppColors.textSecDark : AppColors.textSecLight)
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
              ),
            ],
          ).animate().fadeIn(delay: 340.ms),

          const SizedBox(height: 24),

          // Terms agreement
          Obx(() => GestureDetector(
            onTap: controller.toggleTerms,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: controller.agreedToTerms.value,
                  onChanged: (_) => controller.toggleTerms(),
                  activeColor: AppColors.tealMid,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Expanded(child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text.rich(TextSpan(
                    style: GoogleFonts.dmSans(fontSize: 12,
                      color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
                    children: [
                      const TextSpan(text: 'I agree to the '),
                      TextSpan(text: 'Terms & Conditions',
                        style: const TextStyle(color: AppColors.tealMid,
                          fontWeight: FontWeight.w600)),
                      const TextSpan(text: ' and '),
                      TextSpan(text: 'Privacy Policy',
                        style: const TextStyle(color: AppColors.tealMid,
                          fontWeight: FontWeight.w600)),
                      const TextSpan(text: ' of Book  My Rehab.'),
                    ],
                  )),
                )),
              ],
            ),
          )).animate().fadeIn(delay: 350.ms),

          const SizedBox(height: 24),

          Row(children: [
            Expanded(child: OutlinedButton(
              onPressed: controller.prevStep,
              child: const Text('Back'),
            )),
            const SizedBox(width: 12),
            Expanded(child: Obx(() => GradientButton(
              label: 'Submit',
              icon: Icons.check_circle_outline_rounded,
              isLoading: controller.isLoading.value,
              onPressed: () {
                /*if (formKey.currentState!.validate()) */
                controller.submit();
              },
            ))),
          ]).animate().fadeIn(delay: 400.ms),
        ],
      ),
    );
  }
}

class _StepTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  const _StepTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.w800,
        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
      const SizedBox(height: 2),
      Text(subtitle, style: GoogleFonts.dmSans(fontSize: 13,
        color: isDark ? AppColors.textSecDark : AppColors.textSecLight)),
    ]);
  }
}

class _FileUploadField extends StatelessWidget {
  final String label;
  final Rx<PlatformFile?> fileObs;
  final VoidCallback onTap;
  
  const _FileUploadField({
    required this.label, 
    required this.fileObs, 
    required this.onTap
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.dmSans(
          fontSize: 13, fontWeight: FontWeight.w500,
          color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
        )),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Obx(() {
            final hasFile = fileObs.value != null;
            final fileName = hasFile ? fileObs.value!.name : 'Tap to upload file';
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.bgDark : AppColors.bgLight,
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  Icon(
                    hasFile ? Icons.check_circle_rounded : Icons.upload_file_rounded,
                    color: hasFile ? AppColors.tealMid : (isDark ? AppColors.textSecDark : AppColors.textSecLight),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      fileName,
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        color: hasFile 
                            ? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)
                            : (isDark ? AppColors.textSecDark : AppColors.textSecLight),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}
