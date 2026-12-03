import 'package:flutter/material.dart';
import '../models/invoice_model.dart';
import '../services/rbc_firebase_service.dart';

class InvoicesListScreen extends StatelessWidget {
  final String currentUserRole;

  const InvoicesListScreen({
    super.key,
    required this.currentUserRole,
  });

  bool get _isAdmin =>
      currentUserRole.toLowerCase() == 'admin' || currentUserRole == 'مدیر';

  @override
  Widget build(BuildContext context) {
    final service = RbcFirebaseService();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('لیست فاکتورها')),
        body: StreamBuilder<List<InvoiceModel>>(
          stream: service.watchActiveInvoicesNewestFirst(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final invoices = snapshot.data ?? const <InvoiceModel>[];
            if (invoices.isEmpty) {
              return const Center(child: Text('هیچ فاکتوری ثبت نشده است.'));
            }

            return ListView.builder(
              itemCount: invoices.length,
              itemBuilder: (context, index) {
                final inv = invoices[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    title: Text(
                      'مشتری: ${inv.customerName} | مبلغ: ${inv.totalAmount} AFN',
                    ),
                    subtitle: Text(
                      'ثبت‌کننده: ${inv.createdBy} | تاریخ: ${inv.createdAt ?? ''}',
                    ),
                    trailing: _isAdmin
                        ? IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await service.deleteInvoiceForEveryone(
                                invoiceId: inv.id,
                                currentUserRole: currentUserRole,
                              );
                            },
                          )
                        : null,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
