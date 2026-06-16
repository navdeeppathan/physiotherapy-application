import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────
//  SHARED LEGAL SCAFFOLD
// ─────────────────────────────────────────────────────────────

class _LegalScaffold extends StatelessWidget {
  final String title;
  final String lastUpdated;
  final List<_LegalSection> sections;

  const _LegalScaffold({
    required this.title,
    required this.lastUpdated,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: Get.back,
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGrad,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(children: [
              const Icon(Icons.gavel_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.dmSans(
                    fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                  Text('Last updated: $lastUpdated',
                    style: GoogleFonts.dmSans(fontSize: 11,
                      color: Colors.white.withOpacity(0.75))),
                ],
              )),
            ]),
          ).animate().fadeIn(duration: 400.ms),

          // Sections
          ...sections.asMap().entries.map((e) =>
            _SectionWidget(section: e.value, index: e.key).animate()
              .fadeIn(delay: Duration(milliseconds: e.key * 80 + 200), duration: 400.ms)
              .slideY(begin: 0.05, end: 0)
          ),
        ],
      ),
    );
  }
}

class _LegalSection {
  final String heading;
  final String body;
  const _LegalSection(this.heading, this.body);
}

class _SectionWidget extends StatelessWidget {
  final _LegalSection section;
  final int index;
  const _SectionWidget({required this.section, required this.index});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 4, height: 16,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGrad,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(section.heading, style: GoogleFonts.dmSans(
            fontSize: 14, fontWeight: FontWeight.w700,
            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight))),
        ]),
        const SizedBox(height: 8),
        Text(section.body, style: GoogleFonts.dmSans(
          fontSize: 13, height: 1.65,
          color: isDark ? AppColors.textSecDark : AppColors.textSecLight)),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  PRIVACY POLICY
// ─────────────────────────────────────────────────────────────

class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    return _LegalScaffold(
      title: 'Privacy Policy',
      lastUpdated: 'March 1, 2026',
      sections: const [
        _LegalSection('1. Introduction',
          'Book My Rehab ("we," "our," or "us") is committed to protecting your personal information. '
          'This Privacy Policy explains how we collect, use, disclose, and safeguard your information '
          'when you use the Book My Rehab Doctor Management Platform.'),
        _LegalSection('2. Information We Collect',
          'We collect information you provide directly, such as your name, email address, phone number, '
          'medical license number, and professional credentials. We also collect usage data including '
          'appointment records, slot configurations, and in-app activity logs.'),
        _LegalSection('3. How We Use Your Information',
          'Your information is used solely to operate and improve the Book My Rehab platform. We use it to '
          'verify your credentials, facilitate appointment management, send important notifications, '
          'and provide customer support. We do not sell your personal data to third parties.'),
        _LegalSection('4. Data Security',
          'We implement industry-standard security measures including AES-256 encryption for data at rest '
          'and TLS 1.3 for data in transit. Access to sensitive data is restricted to authorized personnel only.'),
        _LegalSection('5. Data Retention',
          'We retain your personal data for as long as your account is active or as required by law. '
          'You may request deletion of your account and associated data at any time by contacting our support team.'),
        _LegalSection('6. Third-Party Services',
          'Book My Rehab may integrate with third-party services such as payment processors and cloud storage providers. '
          'These services have their own privacy policies and we encourage you to review them.'),
        _LegalSection('7. Your Rights',
          'You have the right to access, correct, or delete your personal data. You may also object to '
          'processing or request data portability. To exercise these rights, contact privacy@gmail.app.'),
        _LegalSection('8. Contact Us',
          'If you have questions about this Privacy Policy, please contact us at:\n'
          'Email: privacy@gmail.app\nAddress: 123 Health Street, Medical District, CA 90210'),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  TERMS & CONDITIONS
// ─────────────────────────────────────────────────────────────

class TermsView extends StatelessWidget {
  const TermsView({super.key});

  @override
  Widget build(BuildContext context) {
    return _LegalScaffold(
      title: 'Terms & Conditions',
      lastUpdated: 'March 1, 2026',
      sections: const [
        _LegalSection('1. Acceptance of Terms',
          'By accessing and using the Book My Rehab Doctor Management Platform, you agree to be bound by these '
          'Terms and Conditions. If you do not agree, please do not use this application.'),
        _LegalSection('2. Eligibility',
          'The Book My Rehab platform is available exclusively to licensed medical professionals. You must hold '
          'valid medical credentials in your jurisdiction and maintain your license in good standing throughout your use of the platform.'),
        _LegalSection('3. Account Registration',
          'You must provide accurate, complete, and current information during registration. Your account '
          'credentials are personal and must not be shared. You are responsible for all activity under your account.'),
        _LegalSection('4. Prohibited Uses',
          'You may not use Book My Rehab to provide unauthorized medical advice, engage in fraudulent activity, '
          'violate patient privacy, or make false claims about your credentials. Any such violations may result in immediate account termination.'),
        _LegalSection('5. Fees and Payments',
          'Consultation fees displayed are set by individual doctors and are illustrative only. '
          'Book My Rehab does not process real payments in this version. All financial transactions must comply with applicable laws and regulations.'),
        _LegalSection('6. Limitation of Liability',
          'Book My Rehab is a scheduling and management tool only. We are not liable for medical outcomes, missed appointments, '
          'technical failures, or any indirect, incidental, or consequential damages arising from your use of the platform.'),
        _LegalSection('7. Intellectual Property',
          'All content, trademarks, and code within Book My Rehab are the intellectual property of Book My Rehab Inc. '
          'You may not reproduce, distribute, or create derivative works without written permission.'),
        _LegalSection('8. Termination',
          'We reserve the right to suspend or terminate accounts that violate these terms, fail credential verification, '
          'or engage in conduct harmful to patients, other providers, or the platform.'),
        _LegalSection('9. Governing Law',
          'These Terms shall be governed by the laws of the State of California, USA, without regard to its conflict of law provisions.'),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  MEDICAL DISCLAIMER
// ─────────────────────────────────────────────────────────────

class DisclaimerView extends StatelessWidget {
  const DisclaimerView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Disclaimer'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: Get.back,
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          // Warning banner
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.warning.withOpacity(0.08),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.warning.withOpacity(0.4), width: 1.5),
            ),
            child: Column(children: [
              const Icon(Icons.health_and_safety_rounded,
                  color: AppColors.warning, size: 44),
              const SizedBox(height: 12),
              Text('Important Medical Disclaimer',
                style: GoogleFonts.dmSans(fontSize: 17, fontWeight: FontWeight.w800,
                  color: AppColors.warning),
                textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                'Please read this disclaimer carefully before using the Book My Rehab platform.',
                style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.warning.withOpacity(0.8)),
                textAlign: TextAlign.center),
            ]),
          ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.97, 0.97)),

          const SizedBox(height: 24),

          ...[
            ('Not a Medical Device', Icons.device_unknown_outlined,
              'Book My Rehab is an administrative management tool designed to help healthcare professionals organize their practice. '
              'It is NOT a medical device and does not provide, facilitate, or assist in clinical diagnosis or treatment decisions.'),
            ('No Medical Advice', Icons.medical_information_outlined,
              'This application does not provide medical advice. All clinical decisions, diagnoses, prescriptions, '
              'and treatment recommendations must be made solely by qualified healthcare professionals in accordance with applicable laws and standards of care.'),
            ('Emergency Services', Icons.emergency_outlined,
              'Book My Rehab must NOT be used in medical emergencies. In the event of a medical emergency, '
              'contact emergency services immediately by calling 911 or your local emergency number.'),
            ('Regulatory Compliance', Icons.gavel_outlined,
              'Healthcare professionals using Book My Rehab are solely responsible for ensuring compliance with all applicable '
              'healthcare regulations, including HIPAA, GDPR, and any other relevant regional healthcare data protection laws.'),
            ('Accuracy of Information', Icons.fact_check_outlined,
              'While we strive for accuracy, Book My Rehab makes no warranties regarding the completeness or accuracy of information '
              'displayed. Doctors are responsible for verifying all patient data and appointment details independently.'),
          ].asMap().entries.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGrad,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(e.value.$2, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.value.$1, style: GoogleFonts.dmSans(
                      fontSize: 13, fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
                    const SizedBox(height: 5),
                    Text(e.value.$3, style: GoogleFonts.dmSans(
                      fontSize: 12, height: 1.6,
                      color: isDark ? AppColors.textSecDark : AppColors.textSecLight)),
                  ],
                )),
              ]),
            ).animate()
              .fadeIn(delay: Duration(milliseconds: e.key * 80 + 300), duration: 400.ms)
              .slideY(begin: 0.05, end: 0),
          )),

          // Acknowledgement
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGrad,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Text(
              'By using Book My Rehab, you acknowledge that you have read, understood, and agree to this Medical Disclaimer. '
              'Questions? Contact us at legal@gmail.app',
              style: GoogleFonts.dmSans(fontSize: 12, color: Colors.white, height: 1.6),
              textAlign: TextAlign.center,
            ),
          ).animate().fadeIn(delay: 700.ms),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
