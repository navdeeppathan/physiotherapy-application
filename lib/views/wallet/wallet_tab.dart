import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../controllers/feature_controllers.dart';

class WalletTab extends StatelessWidget {
  const WalletTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = Get.put(WalletController());

    return Scaffold(
      backgroundColor: Colors.transparent, // Background handled by MainShellView
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.tealMid),
          );
        }

        final balance = controller.balance.value;
        final currency = controller.currency.value;
        final currencySymbol = currency == 'INR' ? '₹' : (currency == 'USD' ? '\$' : currency);
        final formattedBalance = '$currencySymbol${balance.toStringAsFixed(2)}';

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          physics: const BouncingScrollPhysics(),
          children: [
            // Wallet Balance Card
            StatCard(
              title: 'Available Balance',
              value: formattedBalance,
              icon: Icons.account_balance_wallet_rounded,
              gradient: const [AppColors.tealMid, AppColors.tealDeep],
              animDelay: 0,
            ),
          
        /*  const SizedBox(height: 24),
          
          // Quick Actions
          Row(
            children: [
              Expanded(
                child: GradientButton(
                  label: 'Withdraw',
                  icon: Icons.account_balance_rounded,
                  colors: const [AppColors.azureMid, AppColors.azureDeep],
                  onPressed: () {
                    // Action
                  },
                ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),
              ),
            ],
          ),*/

          const SizedBox(height: 20),

          // Wallet History Title
          Text(
            'Wallet History',
            style: GoogleFonts.dmSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            ),
          ).animate().fadeIn(delay: 200.ms),

          const SizedBox(height: 16),
          if (controller.isHistoryLoading.value)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: CircularProgressIndicator(color: AppColors.tealMid)),
            )
          else if (controller.history.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_rounded,
                      size: 48,
                      color: isDark ? AppColors.textSecDark.withOpacity(0.5) : AppColors.textSecLight.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No payment history found',
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...controller.history.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;

              final title = item['description']?.toString() ?? item['title']?.toString() ?? 'Transaction';
              final date = item['created_at']?.toString() ?? item['date']?.toString() ?? '';
              
              final isCredit = (item['type']?.toString().toLowerCase() != 'debit') && (item['type']?.toString().toLowerCase() != 'withdrawal');
              final sign = isCredit ? '+' : '-';
              final amountValue = double.tryParse(item['amount']?.toString() ?? '0') ?? 0.0;
              final amountStr = '$sign$currencySymbol${amountValue.toStringAsFixed(2)}';

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildHistoryItem(
                  context,
                  title: title,
                  date: date,
                  amount: amountStr,
                  isCredit: isCredit,
                  delay: 200 + (index * 50),
                ),
              );
            }),
          
          const SizedBox(height: 100), // padding for bottom nav
        ],
      );
      }),
    );
  }

  Widget _buildHistoryItem(
    BuildContext context, {
    required String title,
    required String date,
    required String amount,
    required bool isCredit,
    required int delay,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isCredit 
                  ? AppColors.success.withOpacity(0.15) 
                  : AppColors.error.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCredit ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
              color: isCredit ? AppColors.success : AppColors.error,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.dmSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: GoogleFonts.dmSans(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: isCredit ? AppColors.success : AppColors.error,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX(begin: 0.1);
  }
}
