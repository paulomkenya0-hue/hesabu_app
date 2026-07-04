import 'package:cloud_firestore/cloud_firestore.dart';

class ExpenseModel {
  final String? id;
  final String description;
  final String category;
  final double amount;
  final DateTime date;
  final String paymentMethod;
  final String? supplierId;
  final String? receiptUrl;
  final String? notes;
  final String createdBy;
  final DateTime createdAt;

  const ExpenseModel({
    this.id,
    required this.description,
    required this.category,
    required this.amount,
    required this.date,
    required this.paymentMethod,
    this.supplierId,
    this.receiptUrl,
    this.notes,
    required this.createdBy,
    required this.createdAt,
  });

  static const categories = [
    (value: 'rent', label: 'Kodi', icon: '🏠'),
    (value: 'utilities', label: 'Huduma (Umeme/Maji)', icon: '💡'),
    (value: 'salaries', label: 'Mishahara', icon: '👥'),
    (value: 'transport', label: 'Usafiri', icon: '🚗'),
    (value: 'marketing', label: 'Matangazo', icon: '📣'),
    (value: 'equipment', label: 'Vifaa', icon: '🖥️'),
    (value: 'internet', label: 'Intaneti', icon: '📶'),
    (value: 'taxes', label: 'Kodi za Serikali', icon: '🏛️'),
    (value: 'food', label: 'Chakula', icon: '🍽️'),
    (value: 'other', label: 'Nyingine', icon: '📦'),
  ];

  static const paymentMethods = [
    (value: 'mpesa', label: 'M-Pesa'),
    (value: 'cash', label: 'Taslimu'),
    (value: 'bank', label: 'Benki'),
    (value: 'airtel', label: 'Airtel Money'),
  ];

  static String categoryLabel(String value) =>
      categories.firstWhere((c) => c.value == value,
          orElse: () => (value: value, label: value, icon: '📦')).label;

  static String categoryIcon(String value) =>
      categories.firstWhere((c) => c.value == value,
          orElse: () => (value: value, label: value, icon: '📦')).icon;

  Map<String, dynamic> toMap() => {
        'description': description,
        'category': category,
        'amount': amount,
        'date': Timestamp.fromDate(date),
        'paymentMethod': paymentMethod,
        'supplierId': supplierId,
        'receiptUrl': receiptUrl,
        'notes': notes,
        'createdBy': createdBy,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory ExpenseModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ExpenseModel(
      id: doc.id,
      description: d['description'],
      category: d['category'],
      amount: (d['amount'] as num).toDouble(),
      date: (d['date'] as Timestamp).toDate(),
      paymentMethod: d['paymentMethod'],
      supplierId: d['supplierId'],
      receiptUrl: d['receiptUrl'],
      notes: d['notes'],
      createdBy: d['createdBy'],
      createdAt: (d['createdAt'] as Timestamp).toDate(),
    );
  }
}
