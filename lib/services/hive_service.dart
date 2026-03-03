import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction.dart';
import '../models/budget.dart';

class HiveService {
  static const String _transactionsBox = 'transactions';
  static const String _budgetsBox = 'budgets';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(TransactionAdapter());
    Hive.registerAdapter(BudgetAdapter());
    await Hive.openBox<Transaction>(_transactionsBox);
    await Hive.openBox<Budget>(_budgetsBox);
  }

  // --- Transactions ---
  static Box<Transaction> get transactionsBox =>
      Hive.box<Transaction>(_transactionsBox);

  static Future<void> addTransaction(Transaction tx) async {
    await transactionsBox.put(tx.id, tx);
  }

  static Future<void> deleteTransaction(String id) async {
    await transactionsBox.delete(id);
  }

  static Future<void> updateTransaction(Transaction tx) async {
    await transactionsBox.put(tx.id, tx);
  }

  static List<Transaction> getAllTransactions() {
    return transactionsBox.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // --- Budgets ---
  static Box<Budget> get budgetsBox => Hive.box<Budget>(_budgetsBox);

  static Future<void> saveBudget(Budget budget) async {
    await budgetsBox.put(budget.id, budget);
  }

  static Future<void> deleteBudget(String id) async {
    await budgetsBox.delete(id);
  }

  static List<Budget> getBudgetsForMonth(int month, int year) {
    return budgetsBox.values
        .where((b) => b.month == month && b.year == year)
        .toList();
  }

  static List<Budget> getAllBudgets() => budgetsBox.values.toList();
}
