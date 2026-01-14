import 'package:flutter/material.dart';
import '../services/api_service.dart';

class BillingPage extends StatefulWidget {
  @override
  State<BillingPage> createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  final TextEditingController searchController = TextEditingController();
  final TextEditingController qtyController = TextEditingController(text: '1');
  final TextEditingController priceController = TextEditingController();

  final TextEditingController discountController = TextEditingController(
    text: '0',
  );
  final TextEditingController salesTaxController = TextEditingController(
    text: '0',
  );
  // ================= CUSTOMER =================
  String customerName = '';
  String mobile = '';
  int? age;
  String? gender;
  String doctorName = '';

  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> batches = [];
  List<Map<String, dynamic>> cartItems = [];

  int? selectedProductId;
  String? selectedBatchNo;

  Map<String, dynamic>? selectedProduct;
  Map<String, dynamic>? selectedBatch;

  int quantity = 1;
  double price = 0.0;
  double gst = 0.0;

  double discountPercent = 0.0;
  double salesTaxPercent = 0.0;

  // ================= SEARCH PRODUCT =================
  Future<void> searchProduct(String q) async {
    if (q.trim().isEmpty) {
      products.clear();
      batches.clear();
      selectedProduct = null;
      selectedBatch = null;
      selectedProductId = null;
      selectedBatchNo = null;
      setState(() {});
      return;
    }

    final result = await ApiService.searchProducts(q.trim());
    products = List<Map<String, dynamic>>.from(result);

    selectedProduct = null;
    selectedBatch = null;
    selectedProductId = null;
    selectedBatchNo = null;
    batches.clear();

    setState(() {});
  }

  // ================= LOAD BATCHES =================
  Future<void> loadBatches(int productId) async {
    final result = await ApiService.getBatches(productId);
    batches = List<Map<String, dynamic>>.from(result);
    selectedBatch = null;
    selectedBatchNo = null;
    setState(() {});
  }

  // ================= VALIDATION =================
  bool isExpired(String expiryDate) {
    final exp = DateTime.parse(expiryDate);
    return exp.isBefore(DateTime.now());
  }

  // ================= CALCULATIONS =================

  // ================= CART CALCULATIONS =================

  // 1️⃣ Sub Total (before discount)
  double get subTotal =>
      cartItems.fold(0, (s, i) => s + (i['price'] * i['quantity']));

  // 2️⃣ Discount amount
  double get discountAmount => subTotal * discountPercent / 100;

  // 3️⃣ Amount after discount
  double get taxableAmount => subTotal - discountAmount;

  // 4️⃣ GST amount (on discounted amount)
  double get totalGst => taxableAmount * gst / 100;

  // 5️⃣ Sales tax amount (on discounted amount)
  double get salesTaxAmount => taxableAmount * salesTaxPercent / 100;

  // 6️⃣ Final grand total
  double get grandTotal => taxableAmount + totalGst + salesTaxAmount;

  // ================= ADD TO CART =================
  void addToCart() {
    if (selectedProduct == null || selectedBatch == null) {
      _toast('Select product and batch');
      return;
    }

    final mrp = double.parse(selectedBatch!['mrp'].toString());

    if (price > mrp) {
      _toast('Selling price cannot exceed MRP ₹$mrp');
      return;
    }

    if (quantity > selectedBatch!['quantity']) {
      _toast('Not enough stock available');
      return;
    }

    final base = price * quantity;
    final gstAmount = base * gst / 100;

    cartItems.add({
      'product_id': selectedProduct!['product_id'],
      'product_name': selectedProduct!['product_name'],
      'batch_no': selectedBatch!['batch_no'],
      'quantity': quantity,
      'price': price,
      'gst_percentage': gst,
      'gst_amount': gstAmount,
      'total': base + gstAmount,
    });

    selectedBatch = null;
    selectedBatchNo = null;
    quantity = 1;
    price = 0;
    qtyController.text = '1';
    priceController.clear();

    setState(() {});
  }

  void removeFromCart(int index) {
    cartItems.removeAt(index);
    setState(() {});
  }

  void updateQuantity(int index, int newQty) {
    if (newQty <= 0) return;

    final item = cartItems[index];
    final base = item['price'] * newQty;
    final gstAmount = base * item['gst_percentage'] / 100;

    item['quantity'] = newQty;
    item['gst_amount'] = gstAmount;
    item['total'] = base + gstAmount;

    setState(() {});
  }

  // ================= SAVE BILL =================
  Future<void> saveBill() async {
    if (cartItems.isEmpty) {
      _toast('Cart is empty');
      return;
    }

    final success = await ApiService.saveBill({
      'customer': {
        'customer_name': customerName,
        'mobile': mobile,
        'age': age,
        'gender': gender,
        'doctor_name': doctorName,
      },
      'items': cartItems,
      'discount_percent': discountPercent,
      'sales_tax_percent': salesTaxPercent,
    });

    if (success) {
      _toast('Bill generated successfully');
      cartItems.clear();
      setState(() {});
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Billing')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Customer Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),

            TextField(
              decoration: InputDecoration(
                labelText: 'Customer Name',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => customerName = v.trim(),
            ),
            SizedBox(height: 8),
            TextField(
              decoration: InputDecoration(
                labelText: 'Mobile Number',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
              onChanged: (v) => mobile = v.trim(),
            ),
            SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Age',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (v) => age = int.tryParse(v),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Gender',
                      border: OutlineInputBorder(),
                    ),
                    items: ['Male', 'Female', 'Other']
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (v) => gender = v,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            TextField(
              decoration: InputDecoration(
                labelText: 'Doctor Name',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => doctorName = v.trim(),
            ),
            SizedBox(height: 16),
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: 'Search product / barcode',
                border: OutlineInputBorder(),
              ),
              onChanged: searchProduct,
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<int>(
              value: selectedProductId,
              decoration: InputDecoration(
                labelText: 'Select Product',
                border: OutlineInputBorder(),
              ),
              items: products.map((p) {
                return DropdownMenuItem<int>(
                  value: p['product_id'],
                  child: Text(p['product_name']),
                );
              }).toList(),
              onChanged: (id) {
                if (id == null) return;
                selectedProductId = id;
                selectedProduct = products.firstWhere(
                  (p) => p['product_id'] == id,
                );

                gst = double.parse(
                  selectedProduct!['gst_percentage'].toString(),
                );

                loadBatches(id);
              },
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: selectedBatchNo,
              decoration: InputDecoration(
                labelText: 'Select Batch',
                border: OutlineInputBorder(),
              ),
              items: batches.where((b) => !isExpired(b['expiry_date'])).map((
                b,
              ) {
                return DropdownMenuItem<String>(
                  value: b['batch_no'],
                  child: Text(
                    '${b['batch_no']} | Qty ${b['quantity']} | MRP ₹${b['mrp']} | Exp ${b['expiry_date']}',
                  ),
                );
              }).toList(),
              onChanged: (batchNo) {
                if (batchNo == null) return;
                final batch = batches.firstWhere(
                  (b) => b['batch_no'] == batchNo,
                );

                selectedBatchNo = batchNo;
                selectedBatch = batch;

                price = double.parse(batch['mrp'].toString());
                priceController.text = price.toStringAsFixed(2);

                quantity = 1;
                qtyController.text = '1';

                setState(() {});
              },
            ),

            const SizedBox(height: 12),

            TextField(
              controller: qtyController,
              decoration: InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (v) => quantity = int.tryParse(v) ?? 1,
            ),

            const SizedBox(height: 12),

            TextField(
              controller: priceController,
              decoration: InputDecoration(
                labelText: 'Selling Price',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (v) => price = double.tryParse(v) ?? 0,
            ),

            const SizedBox(height: 12),
            Text('GST: $gst%', style: TextStyle(fontWeight: FontWeight.bold)),

            const SizedBox(height: 12),
            TextField(
              controller: discountController,
              decoration: InputDecoration(
                labelText: 'Discount (%)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (v) {
                discountPercent = double.tryParse(v) ?? 0;
                setState(() {});
              },
            ),

            const SizedBox(height: 12),
            TextField(
              controller: salesTaxController,
              decoration: InputDecoration(
                labelText: 'Sales Tax (%)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (v) {
                salesTaxPercent = double.tryParse(v) ?? 0;
                setState(() {});
              },
            ),

            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: addToCart,
              icon: Icon(Icons.add_shopping_cart),
              label: Text('Add to Cart'),
            ),

            if (cartItems.isNotEmpty) ...[
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _summaryRow('Sub Total', subTotal),
                      _summaryRow('Discount', discountAmount),
                      _summaryRow('GST', totalGst),
                      _summaryRow('Sales Tax', salesTaxAmount),
                      Divider(),
                      _summaryRow('Grand Total', grandTotal, bold: true),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveBill,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Generate Bill', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, double value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          '₹${value.toStringAsFixed(2)}',
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
