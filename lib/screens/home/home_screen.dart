import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/category.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/profile_provider.dart';
import '../../models/transaction.dart';
import '../transactions/transactions_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txNotifier = ref.read(transactionProvider.notifier);
    final profile = ref.watch(profileProvider);
    final now = DateTime.now();

    final monthIncome = txNotifier.incomeForMonth(now.month, now.year);
    final monthExpense = txNotifier.expenseForMonth(now.month, now.year);
    final totalBalance = txNotifier.totalBalance;
    final recent = txNotifier.recentTransactions;

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(profile, context),
              // Balance Card
              Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildBalanceCard(
                      totalBalance,
                      monthIncome,
                      monthExpense,
                    ),
                  )
                  .animate()
                  .fadeIn(duration: 500.ms, delay: 200.ms)
                  .slideY(begin: 0.2, end: 0),
              const Gap(28),
              // Recent Transactions
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Transactions',
                      style: AppTextStyles.headlineSmall,
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TransactionsScreen(),
                        ),
                      ),
                      child: Text(
                        'See All',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (recent.isEmpty)
                _buildEmptyState()
              else
                ...recent.asMap().entries.map(
                  (e) =>
                      Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 4,
                            ),
                            child: _TransactionTile(tx: e.value),
                          )
                          .animate(delay: Duration(milliseconds: 100 * e.key))
                          .fadeIn(duration: 400.ms)
                          .slideX(begin: 0.1, end: 0),
                ),
              const Gap(100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ProfileState profile, BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good Morning'
        : hour < 17
        ? 'Good Afternoon'
        : 'Good Evening';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting + ',',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textLight,
                ),
              ),
              Text(profile.name, style: AppTextStyles.displaySmall),
            ],
          ),
          const Spacer(),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(profile.emoji, style: const TextStyle(fontSize: 26)),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms);
  }

  Widget _buildBalanceCard(double balance, double income, double expense) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.darkGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBg.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Balance',
            style: AppTextStyles.bodyMedium.copyWith(
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          const Gap(8),
          Text(
            CurrencyFormatter.format(balance),
            style: AppTextStyles.displayMedium.copyWith(
              color: Colors.white,
              fontSize: 34,
            ),
          ),
          const Gap(24),
          Row(
            children: [
              _BalanceStat(
                label: 'Income',
                amount: income,
                icon: Icons.arrow_downward_rounded,
                color: AppColors.primary,
              ),
              const SizedBox(width: 32),
              _BalanceStat(
                label: 'Expense',
                amount: expense,
                icon: Icons.arrow_upward_rounded,
                color: AppColors.expense,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Text('💸', style: TextStyle(fontSize: 52)),
          const Gap(12),
          Text(
            'No transactions yet',
            style: AppTextStyles.headlineSmall.copyWith(
              color: AppColors.textLight,
            ),
          ),
          const Gap(8),
          Text(
            'Tap the + button to add your first transaction',
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _BalanceStat extends StatelessWidget {
  final String label;
  final double amount;
  final IconData icon;
  final Color color;

  const _BalanceStat({
    required this.label,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const Gap(10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                color: Colors.white.withOpacity(0.6),
              ),
            ),
            Text(
              CurrencyFormatter.formatCompact(amount),
              style: AppTextStyles.labelLarge.copyWith(color: Colors.white),
            ),
          ],
        ),
      ],
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final Transaction tx;
  const _TransactionTile({required this.tx});

  @override
  Widget build(BuildContext context) {
    final category = AppCategories.findById(tx.categoryId);
    final color = tx.isIncome ? AppColors.income : AppColors.expense;

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: (category?.color ?? color).withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              category?.icon ?? Icons.circle,
              color: category?.color ?? color,
              size: 22,
            ),
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.title, style: AppTextStyles.labelLarge),
                const Gap(3),
                Text(
                  DateFormatter.formatRelative(tx.date),
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            CurrencyFormatter.formatWithSign(tx.amount, tx.isIncome),
            style: AppTextStyles.labelLarge.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
