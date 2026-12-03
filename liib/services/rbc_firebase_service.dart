import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/invoice_model.dart';
import '../models/product_model.dart';
import '../models/receipt_model.dart';

class RbcFirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// دریافت لیست اجناس برای پر کردن خودکار دسته‌بندی و ویژگی‌ها
  Stream<List<ProductModel>> watchProducts() {
    return _db.collection('products').snapshots().map((snap) {
      return snap.docs
          .map((d) => ProductModel.fromMap(d.id, d.data()))
          .toList();
    });
  }

  /// ثبت فاکتور جدید همراه با نام کاربری کارمند و زمان سرور
  Future<void> createInvoice({
    required InvoiceModel invoice,
    required String employeeUsername,
    required String employeeUid,
  }) async {
    await _db.collection('invoices').add(
          invoice.toCreateMap(
            employeeUsername: employeeUsername,
            employeeUid: employeeUid,
          ),
        );
  }

  /// مشاهده زنده فاکتورهای فعال مرتب‌شده از جدیدترین به قدیمی‌ترین
  /// با فیلتر isDeleted == false تا فاکتور حذف‌شده برای همه از بین برود
  Stream<List<InvoiceModel>> watchActiveInvoicesNewestFirst() {
    return _db
        .collection('invoices')
        .where('isDeleted', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
      return snap.docs.map((doc) => InvoiceModel.fromDoc(doc)).toList();
    });
  }

  /// حذف دائمی فاکتور توسط مدیر برای همه کاربران
  /// از soft-delete + delete استفاده می‌کند تا هیچ دستگاهی دوباره سینک نکند
  Future<void> deleteInvoiceForEveryone({
    required String invoiceId,
    required String currentUserRole,
  }) async {
    if (currentUserRole.toLowerCase() != 'admin' &&
        currentUserRole != 'مدیر') {
      throw Exception('فقط مدیر اجازه حذف فاکتور را دارد.');
    }

    final docRef = _db.collection('invoices').doc(invoiceId);
    await docRef.set({'isDeleted': true}, SetOptions(merge: true));
    await docRef.delete();
  }

  /// مشاهده زنده هزینه‌ها مرتب‌شده از جدیدترین به قدیمی‌ترین
  Stream<QuerySnapshot<Map<String, dynamic>>> watchExpensesNewestFirst() {
    return _db
        .collection('expenses')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// مشاهده زنده رسیدها مرتب‌شده از جدیدترین به قدیمی‌ترین
  Stream<List<ReceiptModel>> watchReceiptsNewestFirst() {
    return _db
        .collection('receipts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
      return snap.docs.map((doc) => ReceiptModel.fromDoc(doc)).toList();
    });
  }
}
