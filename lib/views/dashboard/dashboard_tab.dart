import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../controllers/dashboard_controller.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class DashboardTab extends GetView<DashboardController> {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      if (controller.isLoading.value) {
        return const _DashboardLoading();
      }

      final earnings = controller.earnings.value;

      return RefreshIndicator(
        onRefresh: controller.loadDashboard,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverList(
                delegate: SliverChildListDelegate([

                  // ── Stats Grid ─────────────────────────────
                  _buildStatsGrid(earnings),
                  const SizedBox(height: 24),

                  // ── Today summary ──────────────────────────
                  SectionHeader(
                    title: "Today's Schedule",
                    actionLabel: 'View All',
                    onAction: () => controller.changeTab(2),
                  ).animate().fadeIn(delay: 300.ms),
                  const SizedBox(height: 12),

                  Obx(() {
                    if (controller.todayAppointments.isEmpty) {
                      return EmptyState(
                        icon: Icons.event_available_outlined,
                        title: 'No appointments today',
                        subtitle: 'Your schedule is clear for today.',
                      );
                    }
                    return Column(
                      children: controller.todayAppointments
                          .asMap()
                          .entries
                          .map((e) => _AppointmentCard(
                                apt: e.value,
                                index: e.key,
                              ))
                          .toList(),
                    );
                  }),

                  const SizedBox(height: 24),

                  // ── Quick Actions ──────────────────────────
                  SectionHeader(
                    title: 'Quick Actions',
                  ).animate().fadeIn(delay: 400.ms),
                  const SizedBox(height: 12),

                  _QuickActionsGrid(),

                  const SizedBox(height: 24),

                  // ── Medical Disclaimer ─────────────────────
                  _MedicalDisclaimerBanner(),
                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatsGrid(EarningsModel? earnings) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.45,
      children: [
        StatCard(
          title: "Today's Earnings",
          value: '\$${(earnings?.todayEarnings ?? 0).toStringAsFixed(0)}',
          icon: Icons.monetization_on_outlined,
          gradient: const [Color(0xFF0D7377), Color(0xFF14A085)],
          animDelay: 0,
        ),
        StatCard(
          title: 'Monthly Revenue',
          value: '\$${(earnings?.monthlyEarnings ?? 0).toStringAsFixed(0)}',
          icon: Icons.bar_chart_rounded,
          gradient: const [Color(0xFF1565C0), Color(0xFF1976D2)],
          animDelay: 100,
        ),
        StatCard(
          title: "Today's Patients",
          value: controller.todayAppointments.length.toString(),
          icon: Icons.people_outline_rounded,
          gradient: const [Color(0xFF6A1B9A), Color(0xFF8E24AA)],
          animDelay: 200,
        ),
        StatCard(
          title: 'Total Patients',
          value: controller.doctor.value?.totalPatients.toString() ?? '0',
          icon: Icons.favorite_border_rounded,
          gradient: const [Color(0xFFBF360C), Color(0xFFE64A19)],
          animDelay: 300,
        ),
      ],
    );
  }
}

// ── Appointment Card ─────────────────────────────────────────

class _AppointmentCard extends StatelessWidget {
  final AppointmentModel apt;
  final int index;

  const _AppointmentCard({required this.apt, required this.index});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // Patient Avatar
            DoctorAvatar(initials: apt.patient.initials, size: 46),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(apt.patient.name,
                    style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
                  const SizedBox(height: 3),
                  Row(children: [
                    const Icon(Icons.access_time_rounded, size: 10,
                        color: AppColors.tealMid),
                    const SizedBox(width: 4),
                    Text(apt.formattedTime,
                      style: GoogleFonts.dmSans(fontSize: 10, color: AppColors.tealMid,
                        fontWeight: FontWeight.w600)),
                    const SizedBox(width: 5),
                    Icon(
                      apt.type == 'video'
                          ? Icons.videocam_outlined
                          : Icons.local_hospital_outlined,
                      size: 12,
                      color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                    ),
                    const SizedBox(width: 3),
                    Text(apt.type == 'video' ? 'Video' : 'In-person',

                      style: GoogleFonts.dmSans(fontSize: 10,
                        color: isDark ? AppColors.textSecDark : AppColors.textSecLight)),
                  ]),
                ],
              ),
            ),

            StatusChip(
              label: apt.status.label,
              color: apt.status.color,
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(delay: Duration(milliseconds: index * 80 + 200), duration: 400.ms)
          .slideX(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
    );
  }
}

// ── Quick Actions Grid ────────────────────────────────────────

class _QuickActionsGrid extends GetView<DashboardController> {
  final _actions = const [
    _QuickAction('Manage Slots', Icons.schedule_rounded,
        [Color(0xFF14A085), Color(0xFF0D7377)], 1),
    _QuickAction('Appointments', Icons.event_note_rounded,
        [Color(0xFF1976D2), Color(0xFF1565C0)], 2),
    _QuickAction('Earnings', Icons.bar_chart_rounded,
        [Color(0xFF8E24AA), Color(0xFF6A1B9A)], 0),
    _QuickAction('Profile', Icons.person_outline_rounded,
        [Color(0xFFE64A19), Color(0xFFBF360C)], 3),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.8,
      children: _actions.asMap().entries.map((e) {
        final a = e.value;
        return _QuickActionTile(
          action: a,
          onTap: () => controller.changeTab(a.tabIndex),
          delay: e.key * 80 + 400,
        );
      }).toList(),
    );
  }
}

class _QuickAction {
  final String label;
  final IconData icon;
  final List<Color> gradient;
  final int tabIndex;
  const _QuickAction(this.label, this.icon, this.gradient, this.tabIndex);
}

class _QuickActionTile extends StatefulWidget {
  final _QuickAction action;
  final VoidCallback onTap;
  final int delay;
  const _QuickActionTile({required this.action, required this.onTap, required this.delay});

  @override
  State<_QuickActionTile> createState() => _QuickActionTileState();
}

class _QuickActionTileState extends State<_QuickActionTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: widget.action.gradient,
              begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: AppShadows.glow(widget.action.gradient.first),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(widget.action.icon, color: Colors.white.withOpacity(0.9), size: 22),
            const SizedBox(width: 8),
            Text(widget.action.label, style: GoogleFonts.dmSans(
              fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
          ]),
        ),
      ),
    ).animate()
      .fadeIn(delay: Duration(milliseconds: widget.delay), duration: 400.ms)
      .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic);
  }
}

// ── Medical Disclaimer Banner ─────────────────────────────────

class _MedicalDisclaimerBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.06),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.warning.withOpacity(0.25)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.health_and_safety_outlined,
            color: AppColors.warning, size: 18),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Medical Disclaimer', style: GoogleFonts.dmSans(
            fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.warning)),
          const SizedBox(height: 3),
          Text(
            'This app is a management tool only and does not provide medical advice. '
            'All medical decisions must be made by qualified healthcare professionals.',
            style: GoogleFonts.dmSans(fontSize: 11, height: 1.5,
              color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
          ),
        ])),
      ]),
    ).animate().fadeIn(delay: 500.ms);
  }
}

// ── Dashboard Loading State ───────────────────────────────────

class _DashboardLoading extends StatelessWidget {
  const _DashboardLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        Row(children: [
          Expanded(child: ShimmerCard(height: 100)),
          const SizedBox(width: 12),
          Expanded(child: ShimmerCard(height: 100)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: ShimmerCard(height: 100)),
          const SizedBox(width: 12),
          Expanded(child: ShimmerCard(height: 100)),
        ]),
        const SizedBox(height: 24),
        ...List.generate(3, (i) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ShimmerCard(height: 72),
        )),
      ]),
    );
  }
}
