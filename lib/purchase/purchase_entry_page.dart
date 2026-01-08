import 'package:flutter/material.dart';
import '../services/api_service.dart';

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

  // ADD NEW ITEM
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

  // SAVE PURCHASE
  Future<void> savePurchase() async {
    if (supplierController.text.isEmpty ||
        invoiceController.text.isEmpty ||
        items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fill all details')),
      );
      return;
    }

    // ITEM VALIDATION
    for (var i in items) {
      if (i['product_id'] == null ||
          i['batch_no'].toString().isEmpty ||
          i['expiry_date'].toString().isEmpty ||
          i['quantity'] <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please fill all item fields')),
        );
        return;
      }
    }

    bool success = await ApiService.savePurchase({
      'supplier_name': supplierController.text,
      'invoice_no': invoiceController.text,
      'invoice_date': DateTime.now().toString().substring(0, 10),
      'items': items,
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Purchase saved successfully')),
      );

      supplierController.clear();
      invoiceController.clear();
      items.clear();
      setState(() {});
    }
  }

  // ITEM CARD
  Widget buildItemCard(int index) {
    final item = items[index];

    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                )
              ],
            ),
            SizedBox(height: 10),

            // PRODUCT DROPDOWN
            DropdownButtonFormField<int>(
              value: item['product_id'],
              decoration: InputDecoration(
                labelText: 'Select Product',
                border: OutlineInputBorder(),
              ),
              items: products.map<DropdownMenuItem<int>>((p) {
                return DropdownMenuItem<int>(
                  value: p['product_id'],
                  child: Text(
                    '${p['product_name']} (ID: ${p['product_id']})',
                  ),
                );
              }).toList(),
              onChanged: (v) {
                setState(() {
                  item['product_id'] = v;
                });
              },
            ),

            SizedBox(height: 10),

            TextField(
              decoration: InputDecoration(
                labelText: 'Batch No',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => item['batch_no'] = v,
            ),
            SizedBox(height: 10),

            TextField(
              decoration: InputDecoration(
                labelText: 'Expiry Date (YYYY-MM-DD)',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => item['expiry_date'] = v,
            ),
            SizedBox(height: 10),

            TextField(
              decoration: InputDecoration(
                labelText: 'MRP',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (v) =>
                  item['mrp'] = double.tryParse(v) ?? 0,
            ),
            SizedBox(height: 10),

            TextField(
              decoration: InputDecoration(
                labelText: 'Purchase Price',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (v) =>
                  item['purchase_price'] = double.tryParse(v) ?? 0,
            ),
            SizedBox(height: 10),

            TextField(
              decoration: InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (v) =>
                  item['quantity'] = int.tryParse(v) ?? 0,
            ),
          ],
        ),
      ),
    );
  }

  // UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Purchase Entry')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: supplierController,
              decoration: InputDecoration(
                labelText: 'Supplier Name',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),

            TextField(
              controller: invoiceController,
              decoration: InputDecoration(
                labelText: 'Invoice No',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),

            ElevatedButton(
              onPressed: addItem,
              child: Text('Add Item'),
            ),
            SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  return buildItemCard(index);
                },
              ),
            ),

            ElevatedButton(
              onPressed: savePurchase,
              child: Text('Save Purchase'),
            ),
          ],
        ),
      ),
    );
  }
}
