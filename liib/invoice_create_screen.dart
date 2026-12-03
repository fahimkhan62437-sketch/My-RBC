import 'package:flutter/material.dart';
import '../models/invoice_model.dart';
import '../models/product_model.dart';
import '../services/rbc_firebase_service.dart';

class InvoiceCreateScreen extends StatefulWidget {
  final String currentUsername;
  final String currentUserUid;
  final String currentUserRole;

  const InvoiceCreateScreen({
    super.key,
    required this.currentUsername,
    required this.currentUserUid,
    required this.currentUserRole,
  });

  @override
  State<InvoiceCreateScreen> createState() => _InvoiceCreateScreenState();
}

class _InvoiceCreateScreenState extends State<InvoiceCreateScreen> {
  final RbcFirebaseService _service = RbcFirebaseService();
  final TextEditingController _customerNameCtrl = TextEditingController();
  final TextEditingController _customerPhoneCtrl = TextEditingController();
  final TextEditingController _productNameCtrl = TextEditingController();
  final TextEditingController _categoryCtrl = TextEditingController();
  final TextEditingController _specsCtrl = TextEditingController();
  final TextEditingController _qtyCtrl = TextEditingController(text: '1');
  final TextEditingController _priceCtrl = TextEditingController();

  final List<InvoiceItemModel> _items = [];
  bool _isSaving = false;

  void _onProductSelected(ProductModel product) {
    setState(() {
      _productNameCtrl.text = product.name;
      _categoryCtrl.text = product.category;
      _specsCtrl.text = product.specs;
      _priceCtrl.text = product.defaultPrice.toString();
    });
  }

  void _addItemToInvoice() {
    final name = _productNameCtrl.text.trim();
    if (name.isEmpty) return;

    final qty = double.tryParse(_qtyCtrl.text.trim()) ?? 1;
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;

    setState(() {
      _items.add(
        InvoiceItemModel(
          productName: name,
          category: _categoryCtrl.text.trim(),
          specs: _specsCtrl.text.trim(),
          quantity: qty,
          unitPrice: price,
        ),
      );
      _productNameCtrl.clear();
      _categoryCtrl.clear();
      _specsCtrl.clear();
      _qtyCtrl.text = '1';
      _priceCtrl.clear();
    });
  }

  double get _totalAmount =>
      _items.fold(0, (sum, item) => sum + item.lineTotal);

  Future<void> _saveInvoice() async {
    if (_items.isEmpty || _customerNameCtrl.text.trim().isEmpty) return;
    setState(() => _isSaving = true);

    try {
      final invoice = InvoiceModel(
        id: '',
        customerName: _customerNameCtrl.text.trim(),
        customerPhone: _customerPhoneCtrl.text.trim(),
        items: List<InvoiceItemModel>.from(_items),
        totalAmount: _totalAmount,
        createdBy: widget.currentUsername,
        creatorId: widget.currentUserUid,
      );

      await _service.createInvoice(
        invoice: invoice,
        employeeUsername: widget.currentUsername,
        employeeUid: widget.currentUserUid,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('فاکتور با موفقیت ثبت شد.')),
        );
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _customerNameCtrl.dispose();
    _customerPhoneCtrl.dispose();
    _productNameCtrl.dispose();
    _categoryCtrl.dispose();
    _specsCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('صدور فاکتور جدید'),
        ),
        body: StreamBuilder<List<ProductModel>>(
          stream: _service.watchProducts(),
          builder: (context, snapshot) {
            final products = snapshot.data ?? const <ProductModel>[];

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'ثبت‌کننده: ${widget.currentUsername}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _customerNameCtrl,
                  decoration: const InputDecoration(labelText: 'نام مشتری'),
                ),
                TextField(
                  controller: _customerPhoneCtrl,
                  decoration: const InputDecoration(labelText: 'شماره تماس'),
                ),
                const SizedBox(height: 16),
                Autocomplete<ProductModel>(
                  displayStringForOption: (p) => p.name,
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    _productNameCtrl.text = textEditingValue.text;
                    if (textEditingValue.text.isEmpty) {
                      return products;
                    }
                    final q = textEditingValue.text.toLowerCase();
                    return products.where(
                      (p) => p.name.toLowerCase().contains(q),
                    );
                  },
                  onSelected: _onProductSelected,
                  fieldViewBuilder: (
                    context,
                    controller,
                    focusNode,
                    onFieldSubmitted,
                  ) {
                    return TextField(
                      controller: controller,
                      focusNode: focusNode,
                      decoration: const InputDecoration(
                        labelText: 'نام جنس',
                      ),
                    );
                  },
                ),
                TextField(
                  controller: _categoryCtrl,
                  decoration: const InputDecoration(labelText: 'نام دسته'),
                ),
                TextField(
                  controller: _specsCtrl,
                  decoration: const InputDecoration(
                    labelText: 'سایر ویژگی‌ها (ابعاد، رنگ، فریم و...)',
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _qtyCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'تعداد'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'قیمت واحد'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _addItemToInvoice,
                  child: const Text('افزودن قلم به فاکتور'),
                ),
                const Divider(height: 24),
                ..._items.map(
                  (item) => ListTile(
                    title: Text('${item.productName} (${item.category})'),
                    subtitle: Text(
                      'ویژگی‌ها: ${item.specs} | تعداد: ${item.quantity} | جمع: ${item.lineTotal}',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'جمع کل فاکتور: $_totalAmount AFN',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _isSaving ? null : _saveInvoice,
                  child: Text(_isSaving ? 'در حال ذخیره...' : 'ذخیره فاکتور'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
