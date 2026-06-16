import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/feature_controllers.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class AppointmentsTab extends GetView<AppointmentsController> {
  const AppointmentsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      if (controller.isLoading.value) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: List.generate(4,
            (i) => Padding(padding: const EdgeInsets.only(bottom: 12),
              child: ShimmerCard(height: 88)))),
        );
      }

      return Column(
        children: [
          // ── Summary chips ────────────────────────────────
          _SummaryRow(),

          // ── Filter tabs ──────────────────────────────────
          _FilterTabBar(),

          // ── List ─────────────────────────────────────────
          Expanded(
            child: Obx(() {
              final list = controller.filtered;
              if (list.isEmpty) {
                return EmptyState(
                  icon: Icons.event_busy_outlined,
                  title: 'No appointments',
                  subtitle: 'No ${_tabLabels[controller.selectedTab.value].toLowerCase()} appointments found.',
                );
              }
              return ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                itemCount: list.length,
                itemBuilder: (_, i) => _AptCard(apt: list[i], index: i),
              );
            }),
          ),
        ],
      );
    });
  }

  static const _tabLabels = [/*'New Request',*/ 'Upcoming', 'Completed', 'Shifted'];
}

class _SummaryRow extends GetView<AppointmentsController> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(children: [
        // _SummaryPill('New', controller.countOf(AppointmentStatus.newRequest),
        //     const Color(0xFFF39C12), 0),
        const SizedBox(width: 8),
        _SummaryPill('Upcoming', controller.countOf(AppointmentStatus.upcoming),
            AppColors.azureMid, 50),
        const SizedBox(width: 8),
        _SummaryPill('Done', controller.countOf(AppointmentStatus.completed),
            AppColors.success, 100),
        const SizedBox(width: 8),
        _SummaryPill('Shifted', controller.countOf(AppointmentStatus.shifted),
            AppColors.error, 150),
      ]),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final int delay;
  const _SummaryPill(this.label, this.count, this.color, this.delay);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: /*Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(children: [
          Text(count.toString(), style: GoogleFonts.dmSans(
            fontSize: 20, fontWeight: FontWeight.w800, color: color)),
          Text(label, style: GoogleFonts.dmSans(
            fontSize: 10, fontWeight: FontWeight.w600,
            color: color.withOpacity(0.8))),
        ]),
      )*/Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: color.withOpacity(0.18)),
        ),
        child: Column(children: [
          Text(count.toString(), style: GoogleFonts.dmSans(
              fontSize: 22, fontWeight: FontWeight.w600, color: color)),
          const SizedBox(height: 2),
          Text(label, style: GoogleFonts.dmSans(
              fontSize: 11, fontWeight: FontWeight.w500,
              color: color.withOpacity(0.75))),
        ]),
      ).animate().fadeIn(delay: Duration(milliseconds: delay), duration: 400.ms),
    );
  }
}

class _FilterTabBar extends GetView<AppointmentsController> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tabs = [/*'New Request',*/ 'Upcoming', 'Completed', 'Shifted'];

    return Obx(() => Container(
      height: 44,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Row(
        children: tabs.asMap().entries.map((e) {
          final isSelected = controller.selectedTab.value == e.key;
          return Expanded(
            child: GestureDetector(
              onTap: () => controller.setTab(e.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                decoration: isSelected
                    ? /*BoxDecoration(
                        gradient: AppColors.primaryGrad,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                        boxShadow: AppShadows.soft(AppColors.tealMid),
                      )*/
                BoxDecoration(
                  color: AppColors.tealMid.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.tealMid.withOpacity(0.3)),
                )
                    : null,
                child: Center(
                  child: Text(e.value, style: GoogleFonts.dmSans(
                    fontSize: 11, fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white
                        : (isDark ? AppColors.textSecDark : AppColors.textSecLight),
                  )),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ));
  }
}

class _AptCard extends StatelessWidget {
  final AppointmentModel apt;
  final int index;
  const _AptCard({required this.apt, required this.index});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.all(0),
        child: Column(
          children: [
            // Top row
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Avatar with type badge
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      DoctorAvatar(initials: apt.patient.initials, size: 50),
                      Positioned(
                        bottom: -4, right: -4,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: apt.type == 'video'
                                ? AppColors.azureMid : AppColors.tealMid,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDark ? AppColors.cardDark : Colors.white,
                              width: 1.5),
                          ),
                          child: Icon(
                            apt.type == 'video'
                                ? Icons.videocam_rounded
                                : Icons.local_hospital_rounded,
                            color: Colors.white, size: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),

                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(apt.patient.name,
                        style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
                      const SizedBox(height: 2),
                      Text('${apt.patient.age} yr • ${apt.patient.gender}',
                        style: GoogleFonts.dmSans(fontSize: 11,
                          color: isDark ? AppColors.textSecDark : AppColors.textSecLight)),
                    ],
                  )),

                  StatusChip(label: apt.status.label, color: apt.status.color),
                ],
              ),
            ),

            // Date/time bar
           /* Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.bgDark.withOpacity(0.4)
                    : AppColors.bgLight,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppRadius.lg)),
              ),
              child: Row(children: [
                _InfoChip(Icons.calendar_today_outlined, apt.formattedDate),
                const SizedBox(width: 12),
                _InfoChip(Icons.access_time_rounded, apt.formattedTime),
                const Spacer(),
                Text('\$${apt.fee.toStringAsFixed(0)}',
                  style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w800,
                    color: AppColors.tealMid)),
              ]),
            )*/

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.bgDark.withOpacity(0.4)
                    : AppColors.bgLight,
                borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(AppRadius.lg)),
              ),
              child: Row(children: [
                _InfoChip(Icons.calendar_today_outlined, apt.formattedDate),
                const SizedBox(width: 12),
                _InfoChip(Icons.access_time_rounded, apt.formattedTime),
                const Spacer(),
                Text('\$${apt.fee.toStringAsFixed(0)}',
                    style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600,
                        color: AppColors.success)),
              ]),
            ),

            // Notes row
            if (apt.notes != null && apt.notes!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: Row(children: [
                  const Icon(Icons.notes_rounded, size: 13, color: AppColors.tealMid),
                  const SizedBox(width: 6),
                  Expanded(child: Text(apt.notes!,
                    style: GoogleFonts.dmSans(fontSize: 11, fontStyle: FontStyle.italic,
                      color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
                    maxLines: 1, overflow: TextOverflow.ellipsis)),
                ]),
              ),

            // Actions row for new request
           /* if (apt.status == AppointmentStatus.newRequest)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                        onPressed: () {
                           Get.find<AppointmentsController>().updateAppointmentAction(apt.id, 'accept');
                        },
                        child: Text('Accept', style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 13)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                        onPressed: () {
                           Get.find<AppointmentsController>().updateAppointmentAction(apt.id, 'reject');
                        },
                        child: Text('Reject', style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 13)),
                      ),
                    ),
                  ],
                ),
              ),*/
          ],
        ),
      ).animate()
        .fadeIn(delay: Duration(milliseconds: index * 60), duration: 400.ms)
        .slideX(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 12,
          color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
      const SizedBox(width: 4),
      Text(label, style: GoogleFonts.dmSans(fontSize: 11,
        color: isDark ? AppColors.textSecDark : AppColors.textSecLight)),
    ]);
  }
}
