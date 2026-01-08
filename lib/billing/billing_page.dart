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

  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> batches = [];

  int? selectedProductId;
  String? selectedBatchNo;

  Map<String, dynamic>? selectedProduct;
  Map<String, dynamic>? selectedBatch;

  int quantity = 1;
  double price = 0.0;
  double gst = 0.0;

  List<Map<String, dynamic>> cartItems = [];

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

    // reset selection on every search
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

  // ================= VALIDATIONS =================
  bool isExpired(String expiryDate) {
    final exp = DateTime.parse(expiryDate);
    return exp.isBefore(DateTime.now());
  }

  // ================= CART CALCULATIONS =================
  double get subTotal =>
      cartItems.fold(0, (s, i) => s + (i['price'] * i['quantity']));

  double get totalGst => cartItems.fold(0, (s, i) => s + i['gst_amount']);

  double get grandTotal => subTotal + totalGst;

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

    // reset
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

    final success = await ApiService.saveBill({'items': cartItems});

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
            // SEARCH
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: 'Search product / barcode',
                border: OutlineInputBorder(),
              ),
              onChanged: searchProduct,
            ),
            const SizedBox(height: 12),

            // PRODUCT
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

            // BATCH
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
                    '${b['batch_no']}'
                    ' | Rack ${selectedProduct?['rack_number'] ?? '-'}'
                    ' | Qty ${b['quantity']}'
                    ' | MRP ₹${b['mrp']}'
                    ' | Exp ${b['expiry_date']}',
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

            // QTY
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

            // PRICE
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
            ElevatedButton.icon(
              onPressed: addToCart,
              icon: Icon(Icons.add_shopping_cart),
              label: Text('Add to Cart'),
            ),

            // CART
            if (cartItems.isNotEmpty) ...[
              const SizedBox(height: 20),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: cartItems.length,
                itemBuilder: (_, i) {
                  final item = cartItems[i];
                  return Card(
                    child: ListTile(
                      title: Text(item['product_name']),
                      subtitle: Text(
                        'Batch ${item['batch_no']} | Qty ${item['quantity']} | ₹${item['price']}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.remove),
                            onPressed: () =>
                                updateQuantity(i, item['quantity'] - 1),
                          ),
                          IconButton(
                            icon: Icon(Icons.add),
                            onPressed: () =>
                                updateQuantity(i, item['quantity'] + 1),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => removeFromCart(i),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _summaryRow('Sub Total', subTotal),
                      _summaryRow('GST', totalGst),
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

  // ================= HELPERS =================
  Widget _summaryRow(String label, double value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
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
      ),
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
