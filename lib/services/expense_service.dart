import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/expense_model.dart';

class ExpenseService {
  final _db = FirebaseFirestore.instance;

  CollectionReference _ref(String businessId) =>
      _db.collection('businesses').doc(businessId).collection('expenses');

  Stream<List<ExpenseModel>> watchExpenses(String businessId) {
    return _ref(businessId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => ExpenseModel.fromDoc(d)).toList());
  }

  Stream<List<ExpenseModel>> watchByMonth(
      String businessId, int year, int month) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1);
    return _ref(businessId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThan: Timestamp.fromDate(end))
        .orderBy('date', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => ExpenseModel.fromDoc(d)).toList());
  }

  Future<void> addExpense(String businessId, ExpenseModel expense) async {
    await _ref(businessId).add(expense.toMap());
  }

  Future<void> deleteExpense(String businessId, String expenseId) async {
    await _ref(businessId).doc(expenseId).delete();
  }

  Map<String, double> groupByCategory(List<ExpenseModel> expenses) {
    final Map<String, double> result = {};
    for (final e in expenses) {
      result[e.category] = (result[e.category] ?? 0) + e.amount;
    }
    return Map.fromEntries(
      result.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
  }
}
