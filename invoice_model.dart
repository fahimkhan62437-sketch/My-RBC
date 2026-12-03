import 'package:cloud_firestore/cloud_firestore.dart';

class InvoiceItemModel {
  final String productName;
  final String category;
  final String specs;
  final double quantity;
  final double unitPrice;

  InvoiceItemModel({
    required this.productName,
    required this.category,
    required this.specs,
    required this.quantity,
    required this.unitPrice,
  });

  double get lineTotal => quantity * unitPrice;

  factory InvoiceItemModel.fromMap(Map<String, dynamic> map) {
    return InvoiceItemModel(
      productName: (map['productName'] ?? '').toString(),
      category: (map['category'] ?? '').toString(),
      specs: (map['specs'] ?? '').toString(),
      quantity: (map['quantity'] ?? 1).toDouble(),
      unitPrice: (map['unitPrice'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productName': productName,
      'category': category,
      'specs': specs,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'lineTotal': lineTotal,
    };
  }
}

class InvoiceModel {
  final String id;
  final String customerName;
  final String customerPhone;
  final List<InvoiceItemModel> items;
  final double totalAmount;
  final String createdBy;
  final String creatorId;
  final bool isDeleted;
  final DateTime? createdAt;

  InvoiceModel({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.items,
    required this.totalAmount,
    required this.createdBy,
    required this.creatorId,
    this.isDeleted = false,
    this.createdAt,
  });

  factory InvoiceModel.fromDoc(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final rawItems = (data['items'] as List<dynamic>?) ?? [];
    final ts = data['createdAt'];

    DateTime? parsedDate;
    if (ts is Timestamp) {
      parsedDate = ts.toDate();
    } else if (ts is int) {
      parsedDate = DateTime.fromMillisecondsSinceEpoch(ts);
    }

    return InvoiceModel(
      id: doc.id,
      customerName: (data['customerName'] ?? '').toString(),
      customerPhone: (data['customerPhone'] ?? '').toString(),
      items: rawItems
          .map((e) => InvoiceItemModel.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      totalAmount: (data['totalAmount'] ?? 0).toDouble(),
      createdBy: (data['createdBy'] ?? '').toString(),
      creatorId: (data['creatorId'] ?? '').toString(),
      isDeleted: data['isDeleted'] == true,
      createdAt: parsedDate,
    );
  }

  Map<String, dynamic> toCreateMap({
    required String employeeUsername,
    required String employeeUid,
  }) {
    return {
      'customerName': customerName,
      'customerPhone': customerPhone,
      'items': items.map((e) => e.toMap()).toList(),
      'totalAmount': totalAmount,
      'createdBy': employeeUsername,
      'creatorId': employeeUid,
      'isDeleted': false,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
