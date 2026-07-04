import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../invoices/invoice_controller.dart';
import '../expenses/expense_controller.dart';

final selectedReportPeriodProvider = StateProvider<int>((ref) => 6);

final monthlyTrendProvider =
    Provider<List<Map<String, dynamic>>>((ref) {
  final invoices =
      ref.watch(invoicesStreamProvider).valueOrNull ?? [];
  final expenses =
      ref.watch(expensesStreamProvider).valueOrNull ?? [];
  final months = ref.watch(selectedReportPeriodProvider);
  final now = DateTime.now();
  final result = <Map<String, dynamic>>[];

  for (int i = months - 1; i >= 0; i--) {
    final targetMonth = DateTime(now.year, now.month - i, 1);
    final nextMonth = DateTime(now.year, now.month - i + 1, 1);

    final monthRevenue = invoices
        .where((inv) =>
            inv.status == 'paid' &&
            inv.paidAt != null &&
            inv.paidAt!.isAfter(targetMonth) &&
            inv.paidAt!.isBefore(nextMonth))
        .fold(0.0, (s, inv) => s + inv.total);

    final monthExpenses = expenses
        .where((e) =>
            e.date.isAfter(targetMonth) && e.date.isBefore(nextMonth))
        .fold(0.0, (s, e) => s + e.amount);

    result.add({
      'month': targetMonth,
      'revenue': monthRevenue,
      'expenses': monthExpenses,
      'profit': monthRevenue - monthExpenses,
    });
  }
  return result;
});

final profitLossProvider = Provider<Map<String, double>>((ref) {
  final trend = ref.watch(monthlyTrendProvider);
  final totalRevenue =
      trend.fold(0.0, (s, m) => s + (m['revenue'] as double));
  final totalExpenses =
      trend.fold(0.0, (s, m) => s + (m['expenses'] as double));
  return {
    'revenue': totalRevenue,
    'expenses': totalExpenses,
    'profit': totalRevenue - totalExpenses,
    'margin': totalRevenue > 0
        ? ((totalRevenue - totalExpenses) / totalRevenue) * 100
        : 0,
  };
});

final outstandingReportProvider =
    Provider<Map<String, dynamic>>((ref) {
  final invoices =
      ref.watch(invoicesStreamProvider).valueOrNull ?? [];
  final now = DateTime.now();
  final unpaid = invoices.where((i) => i.status == 'unpaid').toList();
  final overdue =
      unpaid.where((i) => i.dueDate.isBefore(now)).toList();
  final partial =
      invoices.where((i) => i.status == 'partial').toList();
  return {
    'unpaidCount': unpaid.length,
    'unpaidTotal': unpaid.fold(0.0, (s, i) => s + i.total),
    'overdueCount': overdue.length,
    'overdueTotal': overdue.fold(0.0, (s, i) => s + i.total),
    'partialCount': partial.length,
    'partialTotal': partial.fold(0.0, (s, i) => s + i.total),
  };
});

final topCustomersProvider =
    Provider<List<Map<String, dynamic>>>((ref) {
  final invoices =
      ref.watch(invoicesStreamProvider).valueOrNull ?? [];
  final Map<String, double> byCustomer = {};
  for (final inv in invoices.where((i) => i.status == 'paid')) {
    byCustomer[inv.customerName] =
        (byCustomer[inv.customerName] ?? 0) + inv.total;
  }
  final sorted = byCustomer.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return sorted
      .take(5)
      .map((e) => {'name': e.key, 'total': e.value})
      .toList();
});
