import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../billing/payment_voucher_page.dart';

class PurchaseEntryPage extends StatefulWidget {
  @override
  State<PurchaseEntryPage> createState() => _PurchaseEntryPageState();
}

class _PurchaseEntryPageState extends State<PurchaseEntryPage> {
  final TextEditingController supplierController = TextEditingController();
  final TextEditingController invoiceController = TextEditingController();

  List<Map<String, dynamic>> items = [];
  List<Map<String, dynamic>> products = [];

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  // LOAD PRODUCTS
  Future<void> loadProducts() async {
    final result = await ApiService.getProducts();
    products = List<Map<String, dynamic>>.from(result);
    setState(() {});
  }

  // ADD ITEM
  void addItem() {
    items.add({
      'product_id': null,
      'batch_no': '',
      'expiry_date': '',
      'mrp': 0.0,
      'purchase_price': 0.0,
      'quantity': 0,
    });
    setState(() {});
  }

  // CALCULATE TOTAL
  double calculateTotalAmount() {
    double total = 0;
    for (var i in items) {
      final price = (i['purchase_price'] ?? 0).toDouble();
      final qty = (i['quantity'] ?? 0);
      total += price * qty;
    }
    return total;
  }

  // SAVE PURCHASE
  Future<void> savePurchase() async {
    if (supplierController.text.isEmpty ||
        invoiceController.text.isEmpty ||
        items.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Fill all details')));
      return;
    }

    for (var i in items) {
      if (i['product_id'] == null ||
          i['batch_no'].toString().isEmpty ||
          i['expiry_date'].toString().isEmpty ||
          i['quantity'] <= 0 ||
          i['purchase_price'] <= 0) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Please fill all item fields')));
        return;
      }
    }

    final totalAmount = calculateTotalAmount();

    bool success = await ApiService.savePurchase({
      'supplier_name': supplierController.text,
      'invoice_no': invoiceController.text,
      'invoice_date': DateTime.now().toString().substring(0, 10),
      'total_amount': totalAmount,
      'paid_amount': 0,
      'balance_amount': totalAmount,
      'payment_status': 'UNPAID',
      'items': items,
    });

    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Purchase saved successfully')));

      supplierController.clear();
      invoiceController.clear();
      items.clear();
      setState(() {});
    }
  }

  // ITEM CARD
  Widget buildItemCard(int index) {
    final item = items[index];

    InputDecoration boxDecoration(String label) => InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.zero),
    );

    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Item ${index + 1}',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    items.removeAt(index);
                    setState(() {});
                  },
                ),
              ],
            ),

            DropdownButtonFormField<int>(
              value: item['product_id'],
              decoration: boxDecoration('Select Product'),
              items: products.map<DropdownMenuItem<int>>((p) {
                return DropdownMenuItem(
                  value: p['product_id'],
                  child: Text(p['product_name']),
                );
              }).toList(),
              onChanged: (v) => setState(() => item['product_id'] = v),
            ),

            SizedBox(height: 8),
            TextField(
              decoration: boxDecoration('Batch No'),
              onChanged: (v) => item['batch_no'] = v,
            ),
            SizedBox(height: 8),
            TextField(
              decoration: boxDecoration('Expiry Date (YYYY-MM-DD)'),
              onChanged: (v) => item['expiry_date'] = v,
            ),
            SizedBox(height: 8),
            TextField(
              decoration: boxDecoration('MRP'),
              keyboardType: TextInputType.number,
              onChanged: (v) => item['mrp'] = double.tryParse(v) ?? 0,
            ),
            SizedBox(height: 8),
            TextField(
              decoration: boxDecoration('Purchase Price'),
              keyboardType: TextInputType.number,
              onChanged: (v) =>
                  item['purchase_price'] = double.tryParse(v) ?? 0,
            ),
            SizedBox(height: 8),
            TextField(
              decoration: boxDecoration('Quantity'),
              keyboardType: TextInputType.number,
              onChanged: (v) => item['quantity'] = int.tryParse(v) ?? 0,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    InputDecoration boxDecoration(String label) => InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.zero),
    );

    return Scaffold(
      backgroundColor: Color(0xFFE8F5E9), // light green
      appBar: AppBar(title: Text('Purchase Entry')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                // -------- SUPPLIER NAME (LEFT) --------
                Expanded(
                  child: TextField(
                    controller: supplierController,
                    decoration: InputDecoration(
                      labelText: 'Supplier Name',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.zero,
                      ),
                      isDense: true, // 🔹 reduce height
                    ),
                  ),
                ),

                SizedBox(width: 12),

                // -------- INVOICE NO (RIGHT) --------
                Expanded(
                  child: TextField(
                    controller: invoiceController,
                    decoration: InputDecoration(
                      labelText: 'Invoice No',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.zero,
                      ),
                      isDense: true, // 🔹 reduce height
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),

            ElevatedButton(
              onPressed: addItem,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFB3E5FC),
                shape: StadiumBorder(),
              ),
              child: Text('Add Item'),
            ),
            SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) => buildItemCard(i),
              ),
            ),

            Row(
              children: [
                // -------- SAVE PURCHASE (LEFT) --------
                Expanded(
                  child: ElevatedButton(
                    onPressed: savePurchase,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFB3E5FC), // light blue
                      shape: StadiumBorder(),
                    ),
                    child: Text('Save Purchase'),
                  ),
                ),

                SizedBox(width: 12),

                // -------- PAYMENT VOUCHER (RIGHT) --------
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFB3E5FC),
                      shape: StadiumBorder(),
                    ),
                    icon: Icon(Icons.receipt_long),
                    label: Text('Payment Voucher'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => PaymentVoucherPage()),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
