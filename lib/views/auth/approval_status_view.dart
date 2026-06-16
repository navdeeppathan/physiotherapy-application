import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

/// Shows approval status: pending, approved, rejected.
/// Receives 'status' argument from navigation.
class ApprovalStatusView extends StatelessWidget {
  const ApprovalStatusView({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    final status = args['status'] as String? ?? 'pending';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final config = _configs[status] ?? _configs['pending']!;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              const Spacer(),

              // Animated illustration
              _StatusIllustration(config: config),

              const SizedBox(height: 36),

              Text(config.title,
                style: GoogleFonts.dmSans(fontSize: 24, fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                textAlign: TextAlign.center).animate().fadeIn(delay: 300.ms),

              const SizedBox(height: 10),

              Text(config.message,
                style: GoogleFonts.dmSans(fontSize: 14, height: 1.6,
                  color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
                textAlign: TextAlign.center).animate().fadeIn(delay: 450.ms),

              const SizedBox(height: 32),

              // Status steps (for pending)
              if (status == 'pending') ...[
                _PendingSteps(),
                const SizedBox(height: 32),
              ],

              // Rejected message
              if (status == 'rejected')
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.error.withOpacity(0.25)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.info_outline_rounded,
                        color: AppColors.error, size: 18),
                    const SizedBox(width: 10),
                    Expanded(child: Text(
                      'Please contact support at support@bookmyrehab.app for assistance.',
                      style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.error),
                    )),
                  ]),
                ).animate().fadeIn(delay: 600.ms),

              const Spacer(),

              // Actions
              GradientButton(
                label: config.buttonLabel,
                colors: status == 'rejected'
                    ? [AppColors.error, const Color(0xFFC0392B)]
                    : null,
                onPressed: () {
                  if (status == 'approved') {
                    Get.offAllNamed(AppRoutes.mainShell);
                  } else {
                    Get.offAllNamed(AppRoutes.login);
                  }
                },
              ).animate().fadeIn(delay: 700.ms),

              const SizedBox(height: 12),

              /*if (status != 'approved')
                TextButton(
                  onPressed: () => Get.offAllNamed(AppRoutes.login),
                  child: const Text('Back to Login'),
                ).animate().fadeIn(delay: 800.ms),*/
            ],
          ),
        ),
      ),
    );
  }

  static final _configs = {
    'pending': _StatusConfig(
      icon: Icons.hourglass_top_rounded,
      color: AppColors.warning,
      title: 'Application Under Review',
      message: 'Your application has been submitted. Our medical board is verifying your credentials. This usually takes 1–2 business days.',
      buttonLabel: 'Back to Login',
    ),
    'approved': _StatusConfig(
      icon: Icons.verified_rounded,
      color: AppColors.success,
      title: 'You\'re All Set!',
      message: 'Your account has been approved. Welcome to Book My Rehab — you can now manage your appointments and patients.',
      buttonLabel: 'Go to Dashboard',
    ),
    'rejected': _StatusConfig(
      icon: Icons.cancel_rounded,
      color: AppColors.error,
      title: 'Application Rejected',
      message: 'We were unable to verify your credentials at this time. Please ensure your documents are valid and up to date.',
      buttonLabel: 'Contact Support',
    ),
  };
}

class _StatusConfig {
  final IconData icon;
  final Color color;
  final String title;
  final String message;
  final String buttonLabel;

  const _StatusConfig({
    required this.icon, required this.color,
    required this.title, required this.message,
    required this.buttonLabel,
  });
}

class _StatusIllustration extends StatefulWidget {
  final _StatusConfig config;
  const _StatusIllustration({required this.config});

  @override
  State<_StatusIllustration> createState() => _StatusIllustrationState();
}

class _StatusIllustrationState extends State<_StatusIllustration>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..repeat(reverse: true);
    _pulse = Tween(begin: 0.9, end: 1.1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) => Transform.scale(
        scale: _pulse.value,
        child: Container(
          width: 120, height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.config.color.withOpacity(0.12),
            border: Border.all(color: widget.config.color.withOpacity(0.3), width: 2),
            boxShadow: AppShadows.glow(widget.config.color),
          ),
          child: Icon(widget.config.icon, color: widget.config.color, size: 52),
        ),
      ),
    ).animate().scale(
        begin: const Offset(0.5, 0.5), end: const Offset(1, 1),
        curve: Curves.elasticOut, duration: 900.ms);
  }
}

class _PendingSteps extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final steps = [
      ('Application Received', 'Your profile has been created', true),
      ('Credential Review', 'Team is verifying your documents', false),
      ('Final Approval', 'Access granted to full dashboard', false),
    ];

    return Column(
      children: steps.asMap().entries.map((e) {
        final isFirst = e.key == 0;
        final isDone  = e.value.$3;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDone
                  ? AppColors.success.withOpacity(0.06)
                  : (isDark ? AppColors.cardDark : Colors.white),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(
                color: isDone ? AppColors.success.withOpacity(0.3)
                    : (isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
            ),
            child: Row(children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: isDone
                      ? AppColors.success.withOpacity(0.15)
                      : (isDark ? AppColors.surfaceDark : AppColors.bgLight),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isDone ? Icons.check_rounded : Icons.radio_button_unchecked_rounded,
                  color: isDone ? AppColors.success : AppColors.textSecLight,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.value.$1, style: GoogleFonts.dmSans(
                  fontSize: 13, fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
                Text(e.value.$2, style: GoogleFonts.dmSans(
                  fontSize: 11, color: isDark ? AppColors.textSecDark : AppColors.textSecLight)),
              ])),
            ]),
          ).animate().fadeIn(delay: Duration(milliseconds: 500 + e.key * 100)).slideX(begin: 0.05),
        );
      }).toList(),
    );
  }
}
