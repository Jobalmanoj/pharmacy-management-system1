import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'bill_invoice_page.dart';

class BillHistoryPage extends StatefulWidget {
  @override
  State<BillHistoryPage> createState() => _BillHistoryPageState();
}

class _BillHistoryPageState extends State<BillHistoryPage> {
  List bills = [];
  bool loading = true;
  final TextEditingController billSearchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadBills();
  }

  Future<void> loadBills() async {
    bills = await ApiService.getBills();
    loading = false;
    setState(() {});
  }

  void searchBill(String q) {
  if (q.isEmpty) {
    loadBills();
    return;
  }

  setState(() {
    bills = bills.where((b) {
      final billNo = (b['bill_no'] ?? '').toString().toLowerCase();
      return billNo.contains(q.toLowerCase());
    }).toList();
  });
}


  @override
  @override
  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(title: Text('Bill History')),
    body: loading
        ? Center(child: CircularProgressIndicator())
        : Column(
            children: [
              // 🔍 Search box
              Padding(
                padding: const EdgeInsets.all(8),
                child: TextField(
                  controller: billSearchController,
                  decoration: InputDecoration(
                    labelText: 'Search Bill No (INV-000001)',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: searchBill,
                ),
              ),

              // 📜 Bill list
              Expanded(
                child: bills.isEmpty
                    ? Center(child: Text('No bills found'))
                    : ListView.builder(
                        itemCount: bills.length,
                        itemBuilder: (context, index) {
                          final b = bills[index];

                          return Card(
                            margin: const EdgeInsets.all(8),
                            child: ListTile(
                              leading: Icon(Icons.receipt_long),
                              title: Text(
                                'Bill No: ${b['bill_no'] ?? ''}',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Date: ${b['bill_date'] ?? ''}'),
                                  if (b['customer_name'] != null)
                                    Text('Customer: ${b['customer_name']}'),
                                  Text(
                                    'Net Amount: ₹${(b['net_amount'] ?? b['total_amount'] ?? 0).toString()}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        BillInvoicePage(billId: b['bill_id']),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
  );
}

}
