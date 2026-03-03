import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/budget.dart';
import '../../models/category.dart';
import '../../providers/budget_provider.dart';
import '../../providers/transaction_provider.dart';

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  final now = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final txNotifier = ref.read(transactionProvider.notifier);
    ref.watch(transactionProvider);
    final catExpenses = txNotifier.expenseByCategory(now.month, now.year);
    final monthBudgets = ref
        .read(budgetProvider.notifier)
        .budgetsForMonth(now.month, now.year);

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        title: Text('Budget', style: AppTextStyles.headlineMedium),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.add_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            onPressed: () => _showAddBudgetDialog(context),
          ),
          const Gap(8),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month_rounded,
                    color: AppColors.primary,
                  ),
                  const Gap(10),
                  Text(
                    DateFormatter.formatMonthYear(now),
                    style: AppTextStyles.headlineSmall,
                  ),
                ],
              ),
            ),
            const Gap(20),
            if (monthBudgets.isEmpty)
              _buildEmpty(context)
            else
              ...monthBudgets.asMap().entries.map((e) {
                final budget = e.value;
                final spent = catExpenses[budget.categoryId] ?? 0;
                return _BudgetCard(
                      budget: budget,
                      spent: spent,
                      onDelete: () => ref
                          .read(budgetProvider.notifier)
                          .deleteBudget(budget.id),
                    )
                    .animate(delay: Duration(milliseconds: 80 * e.key))
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.1, end: 0);
              }),
            const Gap(100),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            const Text('🎯', style: TextStyle(fontSize: 60)),
            const Gap(16),
            Text(
              'No budgets set',
              style: AppTextStyles.headlineSmall.copyWith(
                color: AppColors.textLight,
              ),
            ),
            const Gap(8),
            Text(
              'Tap + to create a monthly budget for a category',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const Gap(20),
            ElevatedButton.icon(
              onPressed: () => _showAddBudgetDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Budget'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddBudgetDialog(BuildContext context) {
    String? selectedCategoryId;
    final limitController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Gap(16),
              Text('Set Budget', style: AppTextStyles.headlineMedium),
              const Gap(16),
              Text('Category', style: AppTextStyles.labelLarge),
              const Gap(10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppCategories.expenseCategories.map((cat) {
                  final sel = selectedCategoryId == cat.id;
                  return GestureDetector(
                    onTap: () => setS(() => selectedCategoryId = cat.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: sel
                            ? cat.color.withOpacity(0.15)
                            : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: sel ? cat.color : Colors.grey.shade200,
                          width: sel ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            cat.icon,
                            size: 15,
                            color: sel ? cat.color : AppColors.textLight,
                          ),
                          const Gap(5),
                          Text(
                            cat.name,
                            style: AppTextStyles.labelMedium.copyWith(
                              color: sel ? cat.color : AppColors.textMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const Gap(16),
              TextField(
                controller: limitController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  hintText: 'Budget limit (₹)',
                  prefixIcon: Icon(Icons.currency_rupee_rounded),
                ),
              ),
              const Gap(20),
              ElevatedButton(
                onPressed: () async {
                  final limit = double.tryParse(limitController.text);
                  if (selectedCategoryId == null ||
                      limit == null ||
                      limit <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Please select a category and enter a valid amount',
                        ),
                      ),
                    );
                    return;
                  }
                  await ref
                      .read(budgetProvider.notifier)
                      .saveBudget(
                        categoryId: selectedCategoryId!,
                        limit: limit,
                        month: now.month,
                        year: now.year,
                      );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save Budget'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final Budget budget;
  final double spent;
  final VoidCallback onDelete;

  const _BudgetCard({
    required this.budget,
    required this.spent,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cat = AppCategories.findById(budget.categoryId);
    final pct = (spent / budget.limit).clamp(0.0, 1.0);
    final isOver = spent > budget.limit;
    final isWarning = pct >= 0.8 && !isOver;
    final statusColor = isOver
        ? AppColors.expense
        : isWarning
        ? AppColors.warning
        : AppColors.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10),
        ],
        border: Border.all(
          color: isOver
              ? AppColors.expense.withOpacity(0.3)
              : Colors.transparent,
          width: isOver ? 1.5 : 0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: (cat?.color ?? AppColors.primary).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  cat?.icon ?? Icons.circle,
                  color: cat?.color ?? AppColors.primary,
                  size: 20,
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cat?.name ?? 'Unknown',
                      style: AppTextStyles.labelLarge,
                    ),
                    Text(
                      '${CurrencyFormatter.format(spent)} of ${CurrencyFormatter.format(budget.limit)}',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              if (isOver)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.expense.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Over!',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.expense,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: AppColors.textLight,
                ),
                onPressed: onDelete,
              ),
            ],
          ),
          const Gap(12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: Colors.grey.shade100,
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              minHeight: 8,
            ),
          ),
          const Gap(6),
          Text(
            '${(pct * 100).toStringAsFixed(0)}% used',
            style: AppTextStyles.bodySmall.copyWith(color: statusColor),
          ),
        ],
      ),
    );
  }
}
