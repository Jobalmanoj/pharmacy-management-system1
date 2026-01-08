import 'package:flutter/material.dart';
import '../services/api_service.dart';

class StockPage extends StatefulWidget {
  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  List<Map<String, dynamic>> stockList = [];

  @override
  void initState() {
    super.initState();
    loadStock();
  }

  Future<void> loadStock() async {
    final data = await ApiService.getStock();

    print('📦 STOCK DATA FROM API: $data'); // 🔍 DEBUG

    stockList = List<Map<String, dynamic>>.from(data);
    setState(() {});
  }

  // ✅ SAFE EXPIRY CHECK
  bool isNearExpiry(String? expiryDate) {
    if (expiryDate == null || expiryDate.isEmpty) return false;

    final exp = DateTime.parse(expiryDate);
    final now = DateTime.now();
    return exp.difference(now).inDays <= 90;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stock / Inventory')),
      body: stockList.isEmpty
          ? const Center(child: Text('No stock available'))
          : ListView.builder(
              itemCount: stockList.length,
              itemBuilder: (context, index) {
                final s = stockList[index];

                final int qty = s['quantity'] ?? 0;
                final bool lowStock = qty < 10;
                final bool nearExpiry =
                    isNearExpiry(s['expiry_date']);

                return Card(
                  color: nearExpiry
                      ? Colors.orange.shade100
                      : lowStock
                          ? Colors.red.shade100
                          : null,
                  child: ListTile(
                    title: Text(
                      s['product_name'] ?? 'Unknown Product',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Batch: ${s['batch_no'] ?? '-'} | '
                      'Exp: ${s['expiry_date'] ?? '-'}',
                    ),
                    trailing: Text(
                      'Qty: $qty',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: lowStock ? Colors.red : Colors.black,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
