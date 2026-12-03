import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import '../models/receipt_model.dart';

/// ویجت نمایش و اشتراک‌گذاری مستقیم تصویر رسید (بدون ذخیره اجباری در گالری)
class ReceiptImageShareView extends StatefulWidget {
  final ReceiptModel receipt;
  final String companyName;

  const ReceiptImageShareView({
    super.key,
    required this.receipt,
    this.companyName = 'RBC Company',
  });

  @override
  State<ReceiptImageShareView> createState() => _ReceiptImageShareViewState();
}

class _ReceiptImageShareViewState extends State<ReceiptImageShareView> {
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isSharing = false;

  Future<void> _shareReceiptAsImage() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);
    try {
      final Uint8List? imageBytes = await _screenshotController.capture(
        pixelRatio: 2.5,
      );
      if (imageBytes == null) return;

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/receipt_${widget.receipt.id}.png');
      await file.writeAsBytes(imageBytes, flush: true);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'رسید پرداخت ${widget.receipt.customerName} - ${widget.companyName}',
      );
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تصویر رسید'),
          actions: [
            IconButton(
              onPressed: _isSharing ? null : _shareReceiptAsImage,
              icon: _isSharing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.share),
              tooltip: 'اشتراک‌گذاری مستقیم تصویر رسید',
            ),
          ],
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Screenshot(
              controller: _screenshotController,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.companyName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(height: 24),
                    _row('مشتری:', widget.receipt.customerName),
                    _row('مبلغ پرداختی:', '${widget.receipt.amountPaid} AFN'),
                    _row('باقی‌داری:', '${widget.receipt.remainingBalance} AFN'),
                    _row('ثبت‌کننده:', widget.receipt.recordedBy),
                    if (widget.receipt.createdAt != null)
                      _row('تاریخ:', widget.receipt.createdAt.toString()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(value),
        ],
      ),
    );
  }
}
