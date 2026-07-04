import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerModel {
  final String? id;
  final String name;
  final String? email;
  final String? phone;
  final String? address;
  final String? tin;
  final double totalInvoiced;
  final double totalPaid;
  final DateTime createdAt;

  const CustomerModel({
    this.id,
    required this.name,
    this.email,
    this.phone,
    this.address,
    this.tin,
    this.totalInvoiced = 0,
    this.totalPaid = 0,
    required this.createdAt,
  });

  double get balance => totalInvoiced - totalPaid;

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
        'tin': tin,
        'totalInvoiced': totalInvoiced,
        'totalPaid': totalPaid,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory CustomerModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return CustomerModel(
      id: doc.id,
      name: d['name'] ?? '',
      email: d['email'],
      phone: d['phone'],
      address: d['address'],
      tin: d['tin'],
      totalInvoiced: (d['totalInvoiced'] as num?)?.toDouble() ?? 0,
      totalPaid: (d['totalPaid'] as num?)?.toDouble() ?? 0,
      createdAt: (d['createdAt'] as Timestamp).toDate(),
    );
  }

  CustomerModel copyWith({double? totalInvoiced, double? totalPaid}) =>
      CustomerModel(
        id: id,
        name: name,
        email: email,
        phone: phone,
        address: address,
        tin: tin,
        totalInvoiced: totalInvoiced ?? this.totalInvoiced,
        totalPaid: totalPaid ?? this.totalPaid,
        createdAt: createdAt,
      );
}
