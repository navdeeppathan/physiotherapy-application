import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../controllers/feature_controllers.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class SlotsTab extends GetView<SlotsController> {
  const SlotsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // ── Calendar ─────────────────────────────────────────
        Obx(() => Container(
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight),
            boxShadow: AppShadows.soft(AppColors.azureDeep),
          ),
          child: TableCalendar(
            firstDay: DateTime.now().subtract(const Duration(days: 30)),
            lastDay: DateTime.now().add(const Duration(days: 90)),
            focusedDay: controller.focusedDay.value,
            selectedDayPredicate: (d) => isSameDay(d, controller.selectedDay.value),
            onDaySelected: controller.onDaySelected,
            calendarFormat: CalendarFormat.week,
            startingDayOfWeek: StartingDayOfWeek.monday,
            headerStyle: HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: GoogleFonts.dmSans(
                fontSize: 14, fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
              leftChevronIcon: Icon(Icons.chevron_left_rounded,
                color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
              rightChevronIcon: Icon(Icons.chevron_right_rounded,
                color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
            ),
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
              weekendStyle: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600,
                color: AppColors.tealMid.withOpacity(0.8)),
            ),
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: AppColors.tealMid.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              todayTextStyle: GoogleFonts.dmSans(
                color: AppColors.tealMid, fontWeight: FontWeight.w700),
              selectedDecoration: const BoxDecoration(
                gradient: AppColors.primaryGrad,
                shape: BoxShape.circle,
              ),
              selectedTextStyle: GoogleFonts.dmSans(
                color: Colors.white, fontWeight: FontWeight.w700),
              defaultTextStyle: GoogleFonts.dmSans(
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
              weekendTextStyle: GoogleFonts.dmSans(
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
              outsideDaysVisible: false,
              cellMargin: const EdgeInsets.all(4),
            ),
          ),
        )),

        // ── Slots header ──────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Obx(() => Row(
            children: [
              Expanded(child: SectionHeader(
                title: 'Slots — ${_fmtDay(controller.selectedDay.value)}',
              )),
              GestureDetector(
                onTap: () => _showAddSlotSheet(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGrad,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    boxShadow: AppShadows.soft(AppColors.tealMid),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.add_rounded, color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Text('Add Slot', style: GoogleFonts.dmSans(
                      fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                  ]),
                ),
              ),
            ],
          )),
        ),

        // ── Slots list ────────────────────────────────────────
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(children: List.generate(3,
                  (i) => Padding(padding: const EdgeInsets.only(bottom: 10),
                    child: ShimmerCard(height: 70)))),
              );
            }

            final list = controller.slotsForSelectedDay;
            if (list.isEmpty) {
              return EmptyState(
                icon: Icons.schedule_outlined,
                title: 'No slots added',
                subtitle: 'Tap "Add Slot" to set your availability for this day.',
                actionLabel: 'Add Slot',
                onAction: () => _showAddSlotSheet(context),
              );
            }

            return ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              itemCount: list.length,
              itemBuilder: (_, i) => _SlotCard(slot: list[i], index: i),
            );
          }),
        ),
      ],
    );
  }

  String _fmtDay(DateTime d) {
    final now = DateTime.now();
    if (isSameDay(d, now)) return 'Today';
    if (isSameDay(d, now.add(const Duration(days: 1)))) return 'Tomorrow';
    return '${d.day}/${d.month}';
  }

  void _showAddSlotSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddSlotSheet(),
    );
  }
}

// ── Slot Card with swipe to delete ───────────────────────────

class _SlotCard extends GetView<SlotsController> {
  final SlotModel slot;
  final int index;
  const _SlotCard({required this.slot, required this.index});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = slot.isBooked ? AppColors.warning : AppColors.success;

    return Dismissible(
      key: Key(slot.id),
      direction: slot.isBooked ? DismissDirection.none : DismissDirection.endToStart,
      onDismissed: (_) => controller.deleteSlot(slot.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: GlassCard(
          padding: const EdgeInsets.all(14),
          borderColor: color.withOpacity(0.2),
          child: Row(children: [
            // Time indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: color.withOpacity(0.25)),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(slot.formattedStartTime, style: GoogleFonts.dmSans(
                  fontSize: 11, fontWeight: FontWeight.w700, color: color)),
                Container(height: 1, width: 36, color: color.withOpacity(0.3),
                  margin: const EdgeInsets.symmetric(vertical: 3)),
                Text(slot.formattedEndTime, style: GoogleFonts.dmSans(
                  fontSize: 11, fontWeight: FontWeight.w700, color: color)),
              ]),
            ),
            const SizedBox(width: 14),

            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(slot.formattedDate, style: GoogleFonts.dmSans(
                  fontSize: 13, fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
                const SizedBox(height: 3),
                StatusChip(
                  label: slot.isBooked ? 'Booked' : 'Available',
                  color: color,
                ),
              ],
            )),

            if (!slot.isBooked)
              const Icon(Icons.swipe_left_rounded, size: 16,
                  color: AppColors.error),
          ]),
        ).animate()
          .fadeIn(delay: Duration(milliseconds: index * 60), duration: 350.ms)
          .slideX(begin: 0.04, end: 0, curve: Curves.easeOutCubic),
      ),
    );
  }
}

// ── Add Slot Bottom Sheet ─────────────────────────────────────

class _AddSlotSheet extends GetView<SlotsController> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomPad = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPad),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.xxl)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            )),
            const SizedBox(height: 20),

            Text('Add Availability Slot',
              style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
            const SizedBox(height: 4),
            Text('Set a new time slot for patient bookings',
              style: GoogleFonts.dmSans(fontSize: 12,
                color: isDark ? AppColors.textSecDark : AppColors.textSecLight)),

            const SizedBox(height: 24),

            // Selected date display
            GestureDetector(
              onTap: () => controller.pickDate(context),
              child: Obx(() => Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.tealMid.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.tealMid.withOpacity(0.25)),
                ),
                child: Row(children: [
                  const Icon(Icons.calendar_today_outlined,
                      color: AppColors.tealMid, size: 16),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      controller.selectedDate.value != null
                          ? '${controller.selectedDate.value!.day}/${controller.selectedDate.value!.month}/${controller.selectedDate.value!.year}'
                          : 'No date selected — pick one from calendar',
                      style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600,
                        color: AppColors.tealMid),overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ]),
              )),
            ),

            const SizedBox(height: 14),

            Row(children: [
              Expanded(child: _TimePickButton(
                label: 'Start Time',
                isStart: true,
              )),
              const SizedBox(width: 12),
              const Icon(Icons.arrow_forward_rounded,
                  color: AppColors.tealMid, size: 18),
              const SizedBox(width: 12),
              Expanded(child: _TimePickButton(
                label: 'End Time',
                isStart: false,
              )),
            ]),

            const SizedBox(height: 24),

            Obx(() => GradientButton(
              label: 'Add Slot',
              icon: Icons.check_rounded,
              isLoading: controller.isLoading.value,
              onPressed: controller.addSlot,
            )),
          ],
        ),
      ),
    );
  }
}

class _TimePickButton extends GetView<SlotsController> {
  final String label;
  final bool isStart;
  const _TimePickButton({required this.label, required this.isStart});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      final time = isStart ? controller.selectedStart.value : controller.selectedEnd.value;
      final hasTime = time != null;

      return GestureDetector(
        onTap: () => isStart ? controller.pickStart(context) : controller.pickEnd(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: hasTime
                ? AppColors.tealMid.withOpacity(0.08)
                : (isDark ? AppColors.bgDark : AppColors.bgLight),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: hasTime
                  ? AppColors.tealMid.withOpacity(0.4)
                  : (isDark ? AppColors.borderDark : AppColors.borderLight),
              width: 1.2,
            ),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.access_time_rounded,
              size: 16, color: hasTime ? AppColors.tealMid : AppColors.textSecLight),
            const SizedBox(width: 8),
            Text(
              hasTime ? controller.formatTime(time!) : label,
              style: GoogleFonts.dmSans(
                fontSize: 13, fontWeight: FontWeight.w600,
                color: hasTime ? AppColors.tealMid
                    : (isDark ? AppColors.textSecDark : AppColors.textSecLight),
              ),
            ),
          ]),
        ),
      );
    });
  }
}
