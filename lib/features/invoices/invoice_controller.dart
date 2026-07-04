import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/invoice_model.dart';
import '../../services/invoice_service.dart';

final invoiceServiceProvider = Provider((ref) => InvoiceService());

// Active business ID — replace with real auth later
const kBusinessId = 'biz001';

final invoicesStreamProvider = StreamProvider<List<InvoiceModel>>((ref) {
  return ref.read(invoiceServiceProvider).watchInvoices(kBusinessId);
});

final invoiceStatsProvider = Provider<Map<String, dynamic>>((ref) {
  final invoices = ref.watch(invoicesStreamProvider).valueOrNull ?? [];

  final totalRevenue = invoices
      .where((i) => i.status == 'paid')
      .fold(0.0, (s, i) => s + i.total);

  final outstanding = invoices
      .where((i) => i.status == 'unpaid' || i.status == 'partial')
      .fold(0.0, (s, i) => s + i.total);

  final overdueCount = invoices
      .where((i) =>
          i.status == 'unpaid' && i.dueDate.isBefore(DateTime.now()))
      .length;

  return {
    'totalRevenue': totalRevenue,
    'outstanding': outstanding,
    'overdueCount': overdueCount,
    'total': invoices.length,
  };
});
