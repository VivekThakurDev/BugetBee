import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/budget.dart';
import '../services/hive_service.dart';
import 'package:uuid/uuid.dart';

final budgetProvider = StateNotifierProvider<BudgetNotifier, List<Budget>>((
  ref,
) {
  return BudgetNotifier();
});

class BudgetNotifier extends StateNotifier<List<Budget>> {
  BudgetNotifier() : super([]) {
    _load();
  }

  void _load() {
    state = HiveService.getAllBudgets();
  }

  Future<void> saveBudget({
    required String categoryId,
    required double limit,
    required int month,
    required int year,
  }) async {
    // Check if budget for this category/month/year exists
    final existing = state
        .where(
          (b) =>
              b.categoryId == categoryId && b.month == month && b.year == year,
        )
        .toList();

    if (existing.isNotEmpty) {
      existing.first.limit = limit;
      await HiveService.saveBudget(existing.first);
    } else {
      final budget = Budget(
        id: const Uuid().v4(),
        categoryId: categoryId,
        limit: limit,
        month: month,
        year: year,
      );
      await HiveService.saveBudget(budget);
    }
    _load();
  }

  Future<void> deleteBudget(String id) async {
    await HiveService.deleteBudget(id);
    _load();
  }

  List<Budget> budgetsForMonth(int month, int year) {
    return state.where((b) => b.month == month && b.year == year).toList();
  }

  Budget? budgetFor(String categoryId, int month, int year) {
    try {
      return state.firstWhere(
        (b) => b.categoryId == categoryId && b.month == month && b.year == year,
      );
    } catch (_) {
      return null;
    }
  }
}
