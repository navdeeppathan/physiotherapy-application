import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

// ═════════════════════════════════════════════════════════════
//  1. CUSTOM CURVED APP BAR
// ═════════════════════════════════════════════════════════════

class MedProAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String subtitle;
  final String initials;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onNotificationTap;

  const MedProAppBar({
    super.key,
    required this.title,
    required this.subtitle,
    required this.initials,
    this.onAvatarTap,
    this.onNotificationTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(140);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipPath(
      clipper: _AppBarClipper(),
      child: Container(
        height: 140,
        decoration: const BoxDecoration(gradient: AppColors.heroGrad),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 16, 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Greeting text (animated)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subtitle,
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.75),
                          letterSpacing: 0.5,
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 500.ms)
                          .slideX(begin: -0.1, end: 0),
                      const SizedBox(height: 2),
                      Text(
                        title,
                        style: GoogleFonts.dmSans(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                          .animate()
                          .fadeIn(delay: 100.ms, duration: 500.ms)
                          .slideX(begin: -0.1, end: 0),
                    ],
                  ),
                ),

                // Notification bell
                GestureDetector(
                  onTap: onNotificationTap,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.notifications_outlined,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      // Unread badge
                      Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE74C3C),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: const Center(
                            child: Text('3',
                              style: TextStyle(
                                color: Colors.white, fontSize: 7,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.8, 0.8)),
                const SizedBox(width: 10),

                // Doctor avatar
                GestureDetector(
                  onTap: onAvatarTap,
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: AppColors.warmGrad,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: AppShadows.glow(AppColors.tealLight),
                    ),
                    child: Center(
                      child: Text(
                        initials,
                        style: GoogleFonts.dmSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 150.ms).scale(
                      begin: const Offset(0.7, 0.7),
                      end: const Offset(1, 1),
                      curve: Curves.elasticOut,
                      duration: 700.ms,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppBarClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 30);
    path.quadraticBezierTo(
      size.width / 2, size.height + 20,
      size.width, size.height - 30,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(_AppBarClipper old) => false;
}

// ═════════════════════════════════════════════════════════════
//  2. FLOATING GLASS BOTTOM NAVIGATION BAR
// ═════════════════════════════════════════════════════════════

class MedProBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const MedProBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    // _NavItem(icon: Icons.grid_view_rounded,   label: 'Dashboard'),
    _NavItem(icon: Icons.event_note_rounded,  label: 'Appointments'),
    _NavItem(icon: Icons.calendar_month_rounded, label: 'Slots'),
    _NavItem(icon: Icons.star_rounded, label: 'Plans'),
    _NavItem(icon: Icons.account_balance_wallet_rounded, label: 'Wallet'),
    _NavItem(icon: Icons.person_outline_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.surfaceDark.withOpacity(0.85)
                  : Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(AppRadius.xxl),
              border: Border.all(
                color: isDark
                    ? AppColors.borderDark.withOpacity(0.5)
                    : AppColors.borderLight,
                width: 1,
              ),
              boxShadow: AppShadows.medium(AppColors.azureDeep),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _items.asMap().entries.map((e) {
                final isSelected = e.key == currentIndex;
                return _NavItemWidget(
                  item: e.value,
                  isSelected: isSelected,
                  onTap: () => onTap(e.key),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

class _NavItemWidget extends StatelessWidget {
  final _NavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItemWidget({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: isSelected
            ? BoxDecoration(
                gradient: AppColors.primaryGrad,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: AppShadows.glow(AppColors.tealMid),
              )
            : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              item.icon,
              size: 22,
              color: isSelected
                  ? Colors.white
                  : (isDark ? AppColors.textSecDark : AppColors.textSecLight),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              child: isSelected
                  ? Row(children: [
                      const SizedBox(width: 6),
                      Text(
                        item.label,
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ])
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
//  3. CUSTOM DRAWER
// ═════════════════════════════════════════════════════════════

class MedProDrawer extends StatelessWidget {
  final String doctorName;
  final String specialization;
  final String initials;
  final VoidCallback onLogout;
  final VoidCallback? onPrivacy;
  final VoidCallback? onTerms;
  final VoidCallback? onDisclaimer;

  const MedProDrawer({
    super.key,
    required this.doctorName,
    required this.specialization,
    required this.initials,
    required this.onLogout,
    this.onPrivacy,
    this.onTerms,
    this.onDisclaimer,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.78,
      backgroundColor: Colors.transparent,
      child: ClipRRect(
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(AppRadius.xxl)),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.bgDark : AppColors.bgLight,
          ),
          child: Column(
            children: [
              // ── Gradient Header ─────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 28),
                decoration: const BoxDecoration(gradient: AppColors.heroGrad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        gradient: AppColors.warmGrad,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: AppShadows.glow(AppColors.tealLight),
                      ),
                      child: Center(
                        child: Text(
                          initials,
                          style: GoogleFonts.dmSans(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ).animate().scale(
                          begin: const Offset(0.7, 0.7),
                          end: const Offset(1, 1),
                          curve: Curves.elasticOut,
                          duration: 600.ms,
                        ),
                    const SizedBox(height: 14),
                    Text(
                      doctorName,
                      style: GoogleFonts.dmSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        specialization,
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ).animate().fadeIn(delay: 200.ms),
                  ],
                ),
              ),

              // ── Menu Items ──────────────────────────────────
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
                  children: [
                    _DrawerTile(
                      icon: Icons.grid_view_rounded,
                      label: 'Dashboard',
                      delay: 0,
                      onTap: () => Navigator.pop(context),
                    ),
                    _DrawerTile(
                      icon: Icons.event_note_rounded,
                      label: 'Appointments',
                      delay: 50,
                      onTap: () => Navigator.pop(context),
                    ),
                    _DrawerTile(
                      icon: Icons.schedule_rounded,
                      label: 'Manage Slots',
                      delay: 100,
                      onTap: () => Navigator.pop(context),
                    ),
                    _DrawerTile(
                      icon: Icons.bar_chart_rounded,
                      label: 'Earnings',
                      delay: 150,
                      onTap: () => Navigator.pop(context),
                    ),
                    _DrawerTile(
                      icon: Icons.star_rounded,
                      label: 'Subscription Plans',
                      delay: 175,
                      onTap: () => Navigator.pop(context),
                    ),
                    _DrawerTile(
                      icon: Icons.person_outline_rounded,
                      label: 'My Profile',
                      delay: 200,
                      onTap: () => Navigator.pop(context),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Divider(
                        color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      ),
                    ),

                    // Legal & compliance
                    _DrawerTile(
                      icon: Icons.privacy_tip_outlined,
                      label: 'Privacy Policy',
                      delay: 250,
                      onTap: () { Navigator.pop(context); onPrivacy?.call(); },
                      isSmall: true,
                    ),
                    _DrawerTile(
                      icon: Icons.article_outlined,
                      label: 'Terms & Conditions',
                      delay: 300,
                      onTap: () { Navigator.pop(context); onTerms?.call(); },
                      isSmall: true,
                    ),
                    _DrawerTile(
                      icon: Icons.medical_information_outlined,
                      label: 'Medical Disclaimer',
                      delay: 350,
                      onTap: () { Navigator.pop(context); onDisclaimer?.call(); },
                      isSmall: true,
                    ),
                  ],
                ),
              ),

              // ── Logout ──────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: GestureDetector(
                  onTap: onLogout,
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: AppColors.error.withOpacity(0.3),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.logout_rounded,
                            color: AppColors.error, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          'Sign Out',
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ).animate().fadeIn(delay: 400.ms),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int delay;
  final bool isSmall;

  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.delay,
    this.isSmall = false,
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
            padding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: isSmall ? 10 : 14,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: isSmall ? 18 : 22,
                  color: isDark ? AppColors.textSecDark : AppColors.tealDeep,
                ),
                const SizedBox(width: 14),
                Text(
                  label,
                  style: GoogleFonts.dmSans(
                    fontSize: isSmall ? 13 : 14,
                    fontWeight: isSmall ? FontWeight.w500 : FontWeight.w600,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay + 200), duration: 350.ms)
      .slideX(begin: -0.05, end: 0);
  }
}

// ═════════════════════════════════════════════════════════════
//  4. GLASSMORPHISM CARD
// ═════════════════════════════════════════════════════════════

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double radius;
  final Color? borderColor;
  final Gradient? gradient;
  final List<BoxShadow>? shadows;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.radius = AppRadius.lg,
    this.borderColor,
    this.gradient,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: padding ?? const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: gradient ??
                LinearGradient(
                  colors: isDark
                      ? [
                          Colors.white.withOpacity(0.08),
                          Colors.white.withOpacity(0.04),
                        ]
                      : [
                          Colors.white.withOpacity(0.9),
                          Colors.white.withOpacity(0.7),
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: borderColor ??
                  (isDark
                      ? AppColors.borderDark.withOpacity(0.5)
                      : AppColors.borderLight),
              width: 1.2,
            ),
            boxShadow: shadows ?? AppShadows.soft(AppColors.azureDeep),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
//  5. GRADIENT BUTTON
// ═════════════════════════════════════════════════════════════

class GradientButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final List<Color>? colors;
  final IconData? icon;
  final double height;

  const GradientButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.colors,
    this.icon,
    this.height = 54,
  });

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors ?? AppColors.primaryGrad.colors;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: widget.height,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors,
              begin: Alignment.centerLeft, end: Alignment.centerRight),
            borderRadius: BorderRadius.circular(AppRadius.md),
            boxShadow: AppShadows.glow(colors.first),
          ),
          child: widget.isLoading
              ? const Center(child: SizedBox(width: 22, height: 22,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)))
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      widget.label,
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
//  6. STAT CARD
// ═════════════════════════════════════════════════════════════

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final List<Color> gradient;
  final int animDelay;
  final String? suffix;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.gradient,
    this.animDelay = 0,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.glow(gradient.first),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: GoogleFonts.dmSans(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              if (suffix != null)
                Padding(
                  padding: const EdgeInsets.only(left: 2, bottom: 2),
                  child: Text(suffix!,
                    style: GoogleFonts.dmSans(
                      fontSize: 12, color: Colors.white.withOpacity(0.8),
                    )),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              color: Colors.white.withOpacity(0.75),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: animDelay), duration: 500.ms)
        .slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic);
  }
}

// ═════════════════════════════════════════════════════════════
//  7. STATUS CHIP
// ═════════════════════════════════════════════════════════════

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const StatusChip({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6, height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 11, fontWeight: FontWeight.w700, color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
//  8. DOCTOR AVATAR
// ═════════════════════════════════════════════════════════════

class DoctorAvatar extends StatelessWidget {
  final String initials;
  final double size;
  final Gradient? gradient;

  const DoctorAvatar({
    super.key,
    required this.initials,
    this.size = 48,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        gradient: gradient ?? AppColors.cardGrad,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          initials,
          style: GoogleFonts.dmSans(
            fontSize: size * 0.32,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
//  9. LOADING SHIMMER CARD
// ═════════════════════════════════════════════════════════════

class ShimmerCard extends StatelessWidget {
  final double height;
  final double width;

  const ShimmerCard({super.key, this.height = 80, this.width = double.infinity});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? AppColors.cardDark : AppColors.borderLight;
    final highlightColor = isDark
        ? AppColors.surfaceDark.withOpacity(0.8)
        : Colors.white.withOpacity(0.8);

    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ).animate(onPlay: (c) => c.repeat())
      .shimmer(duration: 1500.ms, color: highlightColor);
  }
}

// ═════════════════════════════════════════════════════════════
//  10. SECTION HEADER
// ═════════════════════════════════════════════════════════════

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(children: [
          Container(
            width: 4, height: 18,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGrad,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: GoogleFonts.dmSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            ),
          ),
        ]),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              actionLabel!,
              style: GoogleFonts.dmSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.tealMid,
              ),
            ),
          ),
      ],
    );
  }
}

// ═════════════════════════════════════════════════════════════
//  11. FORM FIELD WRAPPER
// ═════════════════════════════════════════════════════════════

class MedTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffix;
  final Widget? prefix;
  final String? Function(String?)? validator;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;
  final void Function(String)? onChanged;

  const MedTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.suffix,
    this.prefix,
    this.validator,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      maxLines: maxLines,
      readOnly: readOnly,
      onTap: onTap,
      onChanged: onChanged,
      style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixIcon: suffix,
        prefixIcon: prefix,
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
//  12. EMPTY STATE
// ═════════════════════════════════════════════════════════════

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        // padding: const EdgeInsets.all(32),
        padding: const EdgeInsets.only(left: 32,right: 32,top: 29,bottom: 29),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 90,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.tealLight.withOpacity(0.2),
                           AppColors.azureLight.withOpacity(0.2)],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 38,
                color: isDark ? AppColors.tealLight : AppColors.tealDeep),
            ),
            const SizedBox(height: 20),
            Text(title,
              style: GoogleFonts.dmSans(fontSize: 17, fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
              textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(subtitle,
              style: GoogleFonts.dmSans(fontSize: 13,
                color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
              textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              const SizedBox(height: 20),
              GradientButton(
                label: actionLabel!, onPressed: onAction,
                height: 40,
                colors: const [AppColors.tealDeep, AppColors.azureMid],
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95));
  }
}
