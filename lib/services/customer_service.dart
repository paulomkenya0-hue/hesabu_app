import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_model.dart';
import '../models/invoice_model.dart';

class CustomerService {
  final _db = FirebaseFirestore.instance;

  CollectionReference _ref(String businessId) =>
      _db.collection('businesses').doc(businessId).collection('customers');

  Stream<List<CustomerModel>> watchCustomers(String businessId) {
    return _ref(businessId)
        .orderBy('name')
        .snapshots()
        .map((s) => s.docs.map((d) => CustomerModel.fromDoc(d)).toList());
  }

  Future<String> addCustomer(
      String businessId, CustomerModel customer) async {
    final ref = await _ref(businessId).add(customer.toMap());
    return ref.id;
  }

  Future<void> updateCustomer(
      String businessId, String customerId, CustomerModel customer) async {
    await _ref(businessId).doc(customerId).update(customer.toMap());
  }

  Future<void> deleteCustomer(
      String businessId, String customerId) async {
    await _ref(businessId).doc(customerId).delete();
  }

  Future<void> updateTotals(
      String businessId, String customerId, InvoiceModel invoice) async {
    await _ref(businessId).doc(customerId).update({
      'totalInvoiced': FieldValue.increment(invoice.total),
    });
  }

  Future<void> recordPayment(
      String businessId, String customerId, double amount) async {
    await _ref(businessId).doc(customerId).update({
      'totalPaid': FieldValue.increment(amount),
    });
  }
}
