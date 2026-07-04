import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/invoice_model.dart';

class InvoiceService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference _invoicesRef(String businessId) =>
      _db.collection('businesses').doc(businessId).collection('invoices');

  Stream<List<InvoiceModel>> watchInvoices(String businessId) {
    return _invoicesRef(businessId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => InvoiceModel.fromDoc(doc)).toList());
  }

  Future<String> createInvoice(
      String businessId, InvoiceModel invoice) async {
    final ref = await _invoicesRef(businessId).add(invoice.toMap());
    return ref.id;
  }

  Future<void> updateStatus(
    String businessId,
    String invoiceId,
    String status, {
    String? paymentMethod,
  }) async {
    await _invoicesRef(businessId).doc(invoiceId).update({
      'status': status,
      'paymentMethod': paymentMethod,
      'paidAt': status == 'paid' ? Timestamp.now() : null,
    });
  }

  Future<void> deleteInvoice(String businessId, String invoiceId) async {
    await _invoicesRef(businessId).doc(invoiceId).delete();
  }

  Future<String> nextInvoiceNumber(String businessId) async {
    final snap = await _invoicesRef(businessId)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    if (snap.docs.isEmpty) {
      return 'INV-${DateTime.now().year}-001';
    }

    final last = snap.docs.first['invoiceNumber'] as String;
    final parts = last.split('-');
    final nextNum = int.parse(parts.last) + 1;
    return 'INV-${DateTime.now().year}-${nextNum.toString().padLeft(3, '0')}';
  }
}
