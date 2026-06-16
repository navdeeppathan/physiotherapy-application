import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../controllers/feature_controllers.dart';
import '../../models/app_models.dart';

class SubscriptionPlanTab extends StatelessWidget {
  const SubscriptionPlanTab({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the controller when this tab is built
    final controller = Get.put(SubscriptionController());
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Subscription Plans',
                  style: GoogleFonts.dmSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
                const SizedBox(height: 6),
                Text(
                  'Manage your current active plan or upgrade to scale your practice efficiently.',
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                  ),
                ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1),
              ],
            ),
          ),
          
          // Filter Tabs
          _FilterTabBar(),

          // Content
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: 3,
                  itemBuilder: (_, i) => const Padding(
                    padding: EdgeInsets.only(bottom: 20),
                    child: ShimmerCard(height: 250),
                  ),
                );
              }

              if (controller.selectedTab.value == 0) {
                // All Plans
                final plans = controller.plans;
                if (plans.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: Text("No plans available.")),
                  );
                }
                return ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 60),
                  itemCount: plans.length,
                  itemBuilder: (_, i) {
                    final plan = plans[i];
                    final isPremium = plan.billingCycle.toLowerCase() == 'yearly'; 
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _PlanCard(plan: plan, index: i, isPremium: isPremium),
                    );
                  },
                );
              } else {
                // Active Plan
                final activePlan = controller.userSubscription.value;
                if (activePlan == null) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: Text("No active subscription plan found.")),
                  );
                }
                
                return ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 60),
                  children: [
                    _ActivePlanCard(subscription: activePlan).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                  ],
                );
              }
            }),
          ),
        ],
      ),
    );
  }
}

class _FilterTabBar extends GetView<SubscriptionController> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tabs = ['All Plans', 'Active Plan'];

    return Obx(() => Container(
      height: 44,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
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
                    ? BoxDecoration(
                        gradient: AppColors.primaryGrad,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                        boxShadow: AppShadows.soft(AppColors.tealMid),
                      )
                    : null,
                child: Center(
                  child: Text(e.value, style: GoogleFonts.dmSans(
                    fontSize: 12, fontWeight: FontWeight.w700,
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

class _PlanCard extends StatelessWidget {
  final SubscriptionPlanModel plan;
  final int index;
  final bool isPremium;

  const _PlanCard({
    required this.plan, 
    required this.index, 
    this.isPremium = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassCard(
      padding: const EdgeInsets.all(0),
      gradient: isPremium ? AppColors.primaryGrad : null, 
      borderColor: isPremium ? Colors.transparent : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isPremium)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
              ),
              child: Center(
                child: Text(
                  'RECOMMENDED',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      plan.name,
                      style: GoogleFonts.dmSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: isPremium 
                            ? Colors.white 
                            : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                      ),
                    ),
                    Icon(
                      isPremium ? Icons.star_rounded : Icons.verified_outlined,
                      color: isPremium ? Colors.amberAccent : AppColors.tealMid,
                      size: 28,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$${double.tryParse(plan.price)?.toStringAsFixed(0) ?? plan.price}',
                      style: GoogleFonts.dmSans(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        height: 1,
                        color: isPremium 
                            ? Colors.white 
                            : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6, left: 4),
                      child: Text(
                        '/${plan.billingCycle}',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isPremium 
                              ? Colors.white.withOpacity(0.8) 
                              : (isDark ? AppColors.textSecDark : AppColors.textSecLight),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                _FeatureRow(
                  text: 'Valid for ${plan.durationDays} days',
                  isPremium: isPremium,
                  isDark: isDark,
                ),
                _FeatureRow(
                  text: 'Full access to all platform features',
                  isPremium: isPremium,
                  isDark: isDark,
                ),
                const SizedBox(height: 16),

                Obx(() {
                  final controller = Get.find<SubscriptionController>();
                  final isSubscribing = controller.subscribingPlanId.value == plan.id;
                  
                  return ElevatedButton(
                    onPressed: isSubscribing ? null : () => controller.subscribeToPlan(plan.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isPremium 
                          ? Colors.white 
                          : (isDark ? AppColors.bgDark : AppColors.tealMid),
                      foregroundColor: isPremium ? AppColors.tealDeep : Colors.white,
                      elevation: 0,
                      minimumSize: const Size(double.infinity, 54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: isPremium 
                            ? BorderSide.none 
                            : const BorderSide(color: Colors.transparent),
                      ),
                    ),
                    child: isSubscribing 
                      ? const SizedBox(
                          width: 24, height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.tealMid),
                        )
                      : Text(
                          'Select Plan',
                          style: GoogleFonts.dmSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: index * 100), duration: 400.ms).slideY(begin: 0.1, end: 0);
  }
}

class _ActivePlanCard extends StatelessWidget {
  final UserSubscriptionModel subscription;
  
  const _ActivePlanCard({required this.subscription});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassCard(
      padding: const EdgeInsets.all(24),
      borderColor: AppColors.tealMid.withOpacity(0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.tealMid.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded, color: AppColors.tealMid, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Active Plan',
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                      ),
                    ),
                    Text(
                      subscription.planName,
                      style: GoogleFonts.dmSans(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Billing Cycle',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subscription.billingCycle.capitalizeFirst ?? subscription.billingCycle,
                    style: GoogleFonts.dmSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Valid Until',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subscription.endDate ?? 'Unlimited',
                    style: GoogleFonts.dmSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
         /* ElevatedButton(
            onPressed: () {
              Get.find<SubscriptionController>().setTab(0); // Go to All Plans to upgrade
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.tealDeep,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(double.infinity, 54),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            child: Text(
              'Upgrade Plan',
              style: GoogleFonts.dmSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),*/
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String text;
  final bool isPremium;
  final bool isDark;

  const _FeatureRow({required this.text, required this.isPremium, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isPremium 
                  ? Colors.white.withOpacity(0.2) 
                  : AppColors.tealMid.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_rounded,
              size: 14,
              color: isPremium ? Colors.white : AppColors.tealMid,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.dmSans(
                fontSize: 14,
                color: isPremium 
                    ? Colors.white.withOpacity(0.95) 
                    : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
