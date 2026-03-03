import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/transaction.dart';
import '../services/hive_service.dart';
import 'package:uuid/uuid.dart';

final transactionProvider =
    StateNotifierProvider<TransactionNotifier, List<Transaction>>((ref) {
      return TransactionNotifier();
    });

class TransactionNotifier extends StateNotifier<List<Transaction>> {
  TransactionNotifier() : super([]) {
    _load();
  }

  void _load() {
    state = HiveService.getAllTransactions();
  }

  Future<void> addTransaction({
    required String title,
    required double amount,
    required bool isIncome,
    required String categoryId,
    required DateTime date,
    String note = '',
  }) async {
    final tx = Transaction(
      id: const Uuid().v4(),
      title: title,
      amount: amount,
      isIncome: isIncome,
      categoryId: categoryId,
      date: date,
      note: note,
    );
    await HiveService.addTransaction(tx);
    _load();
  }

  Future<void> deleteTransaction(String id) async {
    await HiveService.deleteTransaction(id);
    _load();
  }

  Future<void> updateTransaction(Transaction tx) async {
    await HiveService.updateTransaction(tx);
    _load();
  }

  // Computed values
  double get totalBalance => totalIncome - totalExpense;
  double get totalIncome =>
      state.where((t) => t.isIncome).fold(0, (s, t) => s + t.amount);
  double get totalExpense =>
      state.where((t) => !t.isIncome).fold(0, (s, t) => s + t.amount);

  List<Transaction> get recentTransactions => state.take(5).toList();

  List<Transaction> filterByMonth(int month, int year) =>
      state.where((t) => t.date.month == month && t.date.year == year).toList();

  double incomeForMonth(int month, int year) => filterByMonth(
    month,
    year,
  ).where((t) => t.isIncome).fold(0, (s, t) => s + t.amount);

  double expenseForMonth(int month, int year) => filterByMonth(
    month,
    year,
  ).where((t) => !t.isIncome).fold(0, (s, t) => s + t.amount);

  Map<String, double> expenseByCategory(int month, int year) {
    final txs = filterByMonth(month, year).where((t) => !t.isIncome);
    final map = <String, double>{};
    for (final tx in txs) {
      map[tx.categoryId] = (map[tx.categoryId] ?? 0) + tx.amount;
    }
    return map;
  }

  // Weekly spending (last 7 days)
  List<double> weeklySpending() {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      return state
          .where(
            (t) =>
                !t.isIncome &&
                t.date.year == day.year &&
                t.date.month == day.month &&
                t.date.day == day.day,
          )
          .fold(0, (s, t) => s + t.amount);
    });
  }
}
