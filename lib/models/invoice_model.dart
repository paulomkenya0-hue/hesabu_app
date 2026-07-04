import 'package:cloud_firestore/cloud_firestore.dart';

class InvoiceItem {
  final String description;
  final double quantity;
  final double unitPrice;
  final double total;

  InvoiceItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
  }) : total = quantity * unitPrice;

  Map<String, dynamic> toMap() => {
        'description': description,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'total': total,
      };

  factory InvoiceItem.fromMap(Map<String, dynamic> map) => InvoiceItem(
        description: map['description'],
        quantity: (map['quantity'] as num).toDouble(),
        unitPrice: (map['unitPrice'] as num).toDouble(),
      );
}

class InvoiceModel {
  final String? id;
  final String invoiceNumber;
  final String customerId;
  final String customerName;
  final String status;
  final DateTime issueDate;
  final DateTime dueDate;
  final List<InvoiceItem> items;
  final double taxRate;
  final String? notes;
  final String? paymentMethod;
  final DateTime? paidAt;
  final String createdBy;
  final DateTime createdAt;

  InvoiceModel({
    this.id,
    required this.invoiceNumber,
    required this.customerId,
    required this.customerName,
    required this.status,
    required this.issueDate,
    required this.dueDate,
    required this.items,
    this.taxRate = 18,
    this.notes,
    this.paymentMethod,
    this.paidAt,
    required this.createdBy,
    required this.createdAt,
  });

  double get subtotal => items.fold(0, (sum, item) => sum + item.total);
  double get taxAmount => subtotal * (taxRate / 100);
  double get total => subtotal + taxAmount;

  Map<String, dynamic> toMap() => {
        'invoiceNumber': invoiceNumber,
        'customerId': customerId,
        'customerName': customerName,
        'status': status,
        'issueDate': Timestamp.fromDate(issueDate),
        'dueDate': Timestamp.fromDate(dueDate),
        'items': items.map((e) => e.toMap()).toList(),
        'subtotal': subtotal,
        'taxRate': taxRate,
        'taxAmount': taxAmount,
        'total': total,
        'notes': notes,
        'paymentMethod': paymentMethod,
        'paidAt': paidAt != null ? Timestamp.fromDate(paidAt!) : null,
        'createdBy': createdBy,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory InvoiceModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return InvoiceModel(
      id: doc.id,
      invoiceNumber: d['invoiceNumber'],
      customerId: d['customerId'],
      customerName: d['customerName'],
      status: d['status'],
      issueDate: (d['issueDate'] as Timestamp).toDate(),
      dueDate: (d['dueDate'] as Timestamp).toDate(),
      items: (d['items'] as List).map((e) => InvoiceItem.fromMap(e)).toList(),
      taxRate: (d['taxRate'] as num).toDouble(),
      notes: d['notes'],
      paymentMethod: d['paymentMethod'],
      paidAt: d['paidAt'] != null ? (d['paidAt'] as Timestamp).toDate() : null,
      createdBy: d['createdBy'],
      createdAt: (d['createdAt'] as Timestamp).toDate(),
    );
  }
}
