import 'package:cloud_firestore/cloud_firestore.dart';

class ReceiptModel {
  final String id;
  final String customerName;
  final double amountPaid;
  final double remainingBalance;
  final String recordedBy;
  final DateTime? createdAt;

  ReceiptModel({
    required this.id,
    required this.customerName,
    required this.amountPaid,
    required this.remainingBalance,
    required this.recordedBy,
    this.createdAt,
  });

  factory ReceiptModel.fromDoc(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final ts = data['createdAt'];
    DateTime? parsedDate;
    if (ts is Timestamp) {
      parsedDate = ts.toDate();
    } else if (ts is int) {
      parsedDate = DateTime.fromMillisecondsSinceEpoch(ts);
    }

    return ReceiptModel(
      id: doc.id,
      customerName: (data['customerName'] ?? '').toString(),
      amountPaid: (data['amountPaid'] ?? 0).toDouble(),
      remainingBalance: (data['remainingBalance'] ?? 0).toDouble(),
      recordedBy: (data['recordedBy'] ?? '').toString(),
      createdAt: parsedDate,
    );
  }
}
