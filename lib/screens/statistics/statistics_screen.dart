import 'package:fl_chart/fl_chart.dart';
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

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  bool _showExpense = true;

  @override
  Widget build(BuildContext context) {
    final txNotifier = ref.read(transactionProvider.notifier);
    ref.watch(transactionProvider);
    final now = DateTime.now();
    final weeklyData = txNotifier.weeklySpending();
    final catBreakdown = txNotifier.expenseByCategory(now.month, now.year);
    final monthIncome = txNotifier.incomeForMonth(now.month, now.year);
    final monthExpense = txNotifier.expenseForMonth(now.month, now.year);
    final total = _showExpense ? monthExpense : monthIncome;

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        title: Text('Statistics', style: AppTextStyles.headlineMedium),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month & Toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormatter.formatMonthYear(now),
                  style: AppTextStyles.headlineSmall,
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      _Tab(
                        label: 'Expense',
                        selected: _showExpense,
                        color: AppColors.expense,
                        onTap: () => setState(() => _showExpense = true),
                      ),
                      _Tab(
                        label: 'Income',
                        selected: !_showExpense,
                        color: AppColors.income,
                        onTap: () => setState(() => _showExpense = false),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Gap(20),
            // Summary Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: _showExpense
                    ? LinearGradient(
                        colors: [
                          AppColors.expense.withOpacity(0.8),
                          AppColors.expense,
                        ],
                      )
                    : AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _showExpense ? 'Total Spent' : 'Total Earned',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const Gap(6),
                  Text(
                    CurrencyFormatter.format(total),
                    style: AppTextStyles.displayMedium.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms),
            const Gap(24),
            // Weekly Bar Chart
            Text('Weekly Spending', style: AppTextStyles.headlineSmall),
            const Gap(12),
            Container(
              height: 200,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: weeklyData.every((v) => v == 0)
                  ? Center(
                      child: Text(
                        'No data yet',
                        style: AppTextStyles.bodyMedium,
                      ),
                    )
                  : BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: (weeklyData.reduce((a, b) => a > b ? a : b) * 1.3)
                            .clamp(100, double.infinity),
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipItem: (_, __, rod, ___) => BarTooltipItem(
                              CurrencyFormatter.formatCompact(rod.toY),
                              const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, _) {
                                final days = [
                                  'Mon',
                                  'Tue',
                                  'Wed',
                                  'Thu',
                                  'Fri',
                                  'Sat',
                                  'Sun',
                                ];
                                final now = DateTime.now();
                                final dayIdx =
                                    (now.weekday - 1 + value.toInt()) % 7;
                                return Text(
                                  days[dayIdx.clamp(0, 6)],
                                  style: AppTextStyles.bodySmall,
                                );
                              },
                            ),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        gridData: FlGridData(
                          drawHorizontalLine: true,
                          getDrawingHorizontalLine: (_) => FlLine(
                            color: Colors.grey.shade100,
                            strokeWidth: 1,
                          ),
                          drawVerticalLine: false,
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: List.generate(
                          7,
                          (i) => BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: weeklyData[i],
                                color: AppColors.primary,
                                width: 20,
                                borderRadius: BorderRadius.circular(6),
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY:
                                      (weeklyData.reduce(
                                                (a, b) => a > b ? a : b,
                                              ) *
                                              1.3)
                                          .clamp(100, double.infinity),
                                  color: Colors.grey.shade50,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ).animate().fadeIn(duration: 500.ms, delay: 100.ms),
            const Gap(24),
            // Category Breakdown
            if (catBreakdown.isNotEmpty) ...[
              Text('Spending by Category', style: AppTextStyles.headlineSmall),
              const Gap(12),
              ...catBreakdown.entries.map((e) {
                final cat = AppCategories.findById(e.key);
                final pct = monthExpense > 0 ? e.value / monthExpense : 0.0;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: (cat?.color ?? AppColors.primary).withOpacity(
                            0.12,
                          ),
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
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  cat?.name ?? 'Other',
                                  style: AppTextStyles.labelLarge,
                                ),
                                Text(
                                  CurrencyFormatter.format(e.value),
                                  style: AppTextStyles.labelLarge.copyWith(
                                    color: AppColors.expense,
                                  ),
                                ),
                              ],
                            ),
                            const Gap(6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: pct.toDouble(),
                                backgroundColor: Colors.grey.shade100,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  cat?.color ?? AppColors.primary,
                                ),
                                minHeight: 6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 300.ms);
              }),
            ],
            const Gap(100),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? color : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : AppColors.textLight,
        ),
      ),
    ),
  );
}
