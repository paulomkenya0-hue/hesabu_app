import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/customer_model.dart';
import '../../services/customer_service.dart';
import '../invoices/invoice_controller.dart' show kBusinessId;

final customerServiceProvider = Provider((ref) => CustomerService());

final customersStreamProvider = StreamProvider<List<CustomerModel>>((ref) {
  return ref.read(customerServiceProvider).watchCustomers(kBusinessId);
});

final customerSearchQueryProvider = StateProvider<String>((ref) => '');

final filteredCustomersProvider = Provider<List<CustomerModel>>((ref) {
  final query = ref.watch(customerSearchQueryProvider);
  final customers =
      ref.watch(customersStreamProvider).valueOrNull ?? [];

  if (query.isEmpty) return customers;
  return customers
      .where((c) =>
          c.name.toLowerCase().contains(query.toLowerCase()) ||
          (c.phone?.contains(query) ?? false))
      .toList();
});

final customerStatsProvider = Provider<Map<String, dynamic>>((ref) {
  final customers =
      ref.watch(customersStreamProvider).valueOrNull ?? [];
  final totalDebt = customers.fold(0.0, (s, c) => s + c.balance);
  final withDebt = customers.where((c) => c.balance > 0).length;
  return {
    'total': customers.length,
    'totalDebt': totalDebt,
    'withDebt': withDebt,
  };
});
