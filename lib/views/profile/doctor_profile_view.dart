import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/feature_controllers.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

/// A premium view showcasing the doctor's full profile details.
class DoctorProfileView extends GetView<ProfileController> {
  const DoctorProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      body: Obx(() {
        final doc = controller.doctor.value;
        if (doc == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Premium App Bar & Banner Header ───────────────────
            SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              stretch: true,
              backgroundColor: isDark ? AppColors.surfaceDark : AppColors.tealDeep,
              elevation: 0,
              leading: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.25),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 16),
                ),
                onPressed: () => Get.back(),
              ),
              actions: [
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.25),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.share_rounded, color: Colors.white, size: 16),
                  ),
                  onPressed: () {
                    Get.snackbar('Share Profile', 'Doctor profile link copied to clipboard.',
                        snackPosition: SnackPosition.BOTTOM);
                  },
                ),
                const SizedBox(width: 8),
              ],
              flexibleSpace: FlexibleSpaceBar(
                stretchModes: const [
                  StretchMode.zoomBackground,
                  StretchMode.blurBackground,
                ],
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Gradient background
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark 
                              ? [const Color(0xFF0F2040), const Color(0xFF0D47A1)]
                              : [AppColors.tealDeep, AppColors.tealLight],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                    // Glass overlay details
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              (isDark ? AppColors.bgDark : AppColors.bgLight),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ),
                    // Centered Profile Image & Info
                    Positioned(
                      bottom: 24,
                      left: 16,
                      right: 16,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Glow Avatar
                          Stack(
                            children: [
                              Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  gradient: AppColors.warmGrad,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 3),
                                  boxShadow: AppShadows.glow(AppColors.tealLight),
                                ),
                                child: Center(
                                  child: Text(
                                    doc.initials,
                                    style: GoogleFonts.dmSans(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 2,
                                right: 2,
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.verified_rounded,
                                    color: AppColors.success,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ],
                          ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                          const SizedBox(width: 16),
                          // Info text
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  doc.fullName,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.35),
                                        offset: const Offset(0, 2),
                                        blurRadius: 4,
                                      )
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  doc.specialization,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 14,
                                    color: Colors.white.withOpacity(0.9),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                _buildStatusBadge(doc.availabilityStatus),
                              ],
                            ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.05, end: 0),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Scrollable Body Sections ──────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Patient view warning preview
                  _buildPreviewWarning(context),
                  const SizedBox(height: 20),

                  // ── Stats Cards Grid ─────────────────────────────
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 2.3,
                    children: [
                      _buildStatCard(context, 'Experience', '${doc.experienceYears}+ Years', Icons.work_history_outlined, AppColors.tealMid),
                      _buildStatCard(context, 'Rating', '${doc.rating} ★', Icons.star_rounded, Colors.amber),
                      _buildStatCard(context, 'Patients', '${doc.totalPatients}+', Icons.people_alt_outlined, AppColors.success),
                      _buildStatCard(context, 'Consult Fee', '₹${doc.consultationFee.toStringAsFixed(0)}', Icons.currency_rupee_rounded, AppColors.info),
                    ],
                  ).animate().fadeIn(delay: 250.ms),
                  const SizedBox(height: 28),

                  // ── About Section ────────────────────────────────
                  const SectionHeader(title: 'About Doctor').animate().fadeIn(delay: 300.ms),
                  const SizedBox(height: 10),
                  Text(
                    doc.bio != null && doc.bio!.trim().isNotEmpty
                        ? doc.bio!
                        : 'Dr. ${doc.fullName} is a dedicated professional specialized in ${doc.specialization} with a passion for delivering premium rehabilitation and healthcare services.',
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      height: 1.5,
                      color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                    ),
                  ).animate().fadeIn(delay: 320.ms),
                  const SizedBox(height: 28),

                  // ── Expertise / Specializations ──────────────────
                  const SectionHeader(title: 'Specialization & Expertise').animate().fadeIn(delay: 350.ms),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildTag(doc.specialization, isPrimary: true),
                      ..._getMockExpertise(doc.specialization).map((tag) => _buildTag(tag, isPrimary: false)),
                    ],
                  ).animate().fadeIn(delay: 370.ms),
                  const SizedBox(height: 28),

                  // ── Qualifications ───────────────────────────────
                  const SectionHeader(title: 'Qualifications & Education').animate().fadeIn(delay: 400.ms),
                  const SizedBox(height: 14),
                  Column(
                    children: [
                      _buildTimelineItem(
                        context: context,
                        title: doc.specialization.toLowerCase().contains('rehab') 
                            ? 'Master of Physiotherapy (MPT)' 
                            : 'Master of Surgery / Specialist MD',
                        institution: 'International University of Health Sciences',
                        year: '2018 – 2020',
                        isLast: false,
                      ),
                      _buildTimelineItem(
                        context: context,
                        title: 'Bachelor of Physiotherapy (BPT) / Medical Degree',
                        institution: 'State Academy of Medical Sciences',
                        year: '2012 – 2017',
                        isLast: false,
                      ),
                      _buildTimelineItem(
                        context: context,
                        title: 'Certified Rehabilitation Practitioner (CRP)',
                        institution: 'National Board of Physical Therapy',
                        year: '2021',
                        isLast: true,
                      ),
                    ],
                  ).animate().fadeIn(delay: 420.ms),
                  const SizedBox(height: 24),

                  // ── Location & Timings ───────────────────────────
                  const SectionHeader(title: 'Location & Hours').animate().fadeIn(delay: 450.ms),
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    radius: AppRadius.md,
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.location_on_outlined, color: AppColors.tealMid, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Primary Clinic', style: GoogleFonts.dmSans(
                                    fontSize: 13, fontWeight: FontWeight.w700,
                                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                  )),
                                  const SizedBox(height: 2),
                                  Text('104 Medical Plaza, Sector 15, Near City Hospital, New Delhi', style: GoogleFonts.dmSans(
                                    fontSize: 11,
                                    color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                                  )),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(height: 1),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.access_time_rounded, color: AppColors.tealMid, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Availability Hours', style: GoogleFonts.dmSans(
                                    fontSize: 13, fontWeight: FontWeight.w700,
                                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                  )),
                                  const SizedBox(height: 2),
                                  Text('Monday – Saturday: 09:00 AM – 06:00 PM\nSunday: Closed', style: GoogleFonts.dmSans(
                                    fontSize: 11,
                                    height: 1.4,
                                    color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                                  )),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 480.ms),
                  const SizedBox(height: 28),

                  // ── Patient Reviews ──────────────────────────────
                  const SectionHeader(title: 'Patient Reviews').animate().fadeIn(delay: 500.ms),
                  const SizedBox(height: 12),
                  Column(
                    children: _getMockReviews().map((review) => _buildReviewCard(context, review)).toList(),
                  ).animate().fadeIn(delay: 520.ms),
                  
                  const SizedBox(height: 24),
                  
                  // Edit Action Button (Shortcut)
                  ElevatedButton.icon(
                    onPressed: () {
                      Get.back();
                      // Tapping this goes back to the profile tab shell
                    },
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    label: const Text('Back to Edit Profile'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                  ).animate().fadeIn(delay: 550.ms),
                ]),
              ),
            ),
          ],
        );
      }),
    );
  }

  // Helper: Status Badge
  Widget _buildStatusBadge(AvailabilityStatus status) {
    Color badgeColor = AppColors.success;
    String label = 'Online';
    IconData icon = Icons.circle;

    if (status == AvailabilityStatus.busy) {
      badgeColor = AppColors.warning;
      label = 'Busy';
      icon = Icons.remove_circle_outline;
    } else if (status == AvailabilityStatus.offline) {
      badgeColor = AppColors.textSecLight;
      label = 'Offline';
      icon = Icons.cancel_outlined;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: badgeColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // Helper: Preview warning badge
  Widget _buildPreviewWarning(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.tealMid.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.tealMid.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.tealMid, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Profile Preview: This shows how your profile card looks to patients seeking consultations.',
              style: GoogleFonts.dmSans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper: Stat Card
  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color iconColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      radius: AppRadius.md,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
                Text(
                  title,
                  style: GoogleFonts.dmSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper: Tag
  Widget _buildTag(String label, {bool isPrimary = false}) {
    final isDark = Get.isDarkMode;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: isPrimary ? AppColors.primaryGrad : null,
        color: isPrimary ? null : (isDark ? AppColors.cardDark : AppColors.borderLight.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: isPrimary ? null : Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: isPrimary ? Colors.white : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
        ),
      ),
    );
  }

  // Helper: Timeline Item
  Widget _buildTimelineItem({
    required BuildContext context,
    required String title,
    required String institution,
    required String year,
    bool isLast = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGrad,
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.glow(AppColors.tealLight),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    institution,
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    year,
                    style: GoogleFonts.dmSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.tealMid,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper: Get Mock Expertise Tags
  List<String> _getMockExpertise(String spec) {
    final s = spec.toLowerCase();
    if (s.contains('sports')) {
      return const ['Athletic Rehab', 'Ligament Injury', 'Joint Mobilization', 'Kinetic Therapy', 'Stretching Care'];
    } else if (s.contains('neuro')) {
      return const ['Stroke Rehab', 'Parkinson Care', 'Balance Training', 'Neuropathy Relief', 'Motor Function'];
    } else if (s.contains('cardio')) {
      return const ['Post-Surgical Cardio', 'Endurance Training', 'Cardiac Conditioning', 'Breathing Exercises'];
    } else if (s.contains('pedi')) {
      return const ['Developmental Milestones', 'Postural Alignment', 'Motor Delay', 'Pediatric Fitness'];
    } else if (s.contains('ortho') || s.contains('bone')) {
      return const ['Bone Health', 'Post-Fracture Rehab', 'Spinal Alignment', 'Sciatica Relief', 'Arthritis Care'];
    } else {
      return const ['Manual Therapy', 'Pain Management', 'Postural Education', 'Exercise Prescription', 'Spinal Decompression'];
    }
  }

  // Helper: Get Mock Reviews list
  List<_MockReview> _getMockReviews() {
    return [
      _MockReview(
        name: 'Aarav Sharma',
        date: 'June 10, 2026',
        rating: 5.0,
        comment: 'Excellent treatment! Under Dr.\'s care, my shoulder pain reduced significantly within 3 sessions. Highly recommended for physical rehab.',
      ),
      _MockReview(
        name: 'Priyanka Sen',
        date: 'May 28, 2026',
        rating: 4.5,
        comment: 'Very professional and polite. Explained the root cause of my lower back pain clearly and prescribed easy home workouts.',
      ),
      _MockReview(
        name: 'Amit Patel',
        date: 'May 15, 2026',
        rating: 5.0,
        comment: 'Fantastic doctor who really cares. The clinic is clean, and the rehabilitation techniques used are very modern.',
      ),
    ];
  }

  // Helper: Review card layout
  Widget _buildReviewCard(BuildContext context, _MockReview review) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final initials = review.name.trim().split(' ').map((e) => e[0]).join().toUpperCase();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        radius: AppRadius.md,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGrad,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.name,
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                        ),
                      ),
                      Text(
                        review.date,
                        style: GoogleFonts.dmSans(
                          fontSize: 9,
                          color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: List.generate(
                    5,
                    (index) => Icon(
                      Icons.star_rounded,
                      color: index < review.rating.floor() ? Colors.amber : Colors.grey.withOpacity(0.3),
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              review.comment,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                height: 1.4,
                color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Private model class for reviews
class _MockReview {
  final String name;
  final String date;
  final double rating;
  final String comment;
  const _MockReview({
    required this.name,
    required this.date,
    required this.rating,
    required this.comment,
  });
}
