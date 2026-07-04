import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/expense_model.dart';
import '../../services/expense_service.dart';
import '../invoices/invoice_controller.dart' show kBusinessId;

final expenseServiceProvider = Provider((ref) => ExpenseService());

final expensesStreamProvider = StreamProvider<List<ExpenseModel>>((ref) {
  return ref.read(expenseServiceProvider).watchExpenses(kBusinessId);
});

final monthlyExpensesProvider = StreamProvider<List<ExpenseModel>>((ref) {
  final now = DateTime.now();
  return ref
      .read(expenseServiceProvider)
      .watchByMonth(kBusinessId, now.year, now.month);
});

final expenseByCategoryProvider = Provider<Map<String, double>>((ref) {
  final expenses = ref.watch(monthlyExpensesProvider).valueOrNull ?? [];
  return ref.read(expenseServiceProvider).groupByCategory(expenses);
});

final totalExpensesProvider = Provider<double>((ref) {
  final expenses = ref.watch(monthlyExpensesProvider).valueOrNull ?? [];
  return expenses.fold(0.0, (s, e) => s + e.amount);
});
