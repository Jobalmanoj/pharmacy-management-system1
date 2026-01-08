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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Bill History')),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : bills.isEmpty
              ? Center(child: Text('No bills found'))
              : ListView.builder(
                  itemCount: bills.length,
                  itemBuilder: (context, index) {
                    final b = bills[index];
                    return Card(
                      margin: EdgeInsets.all(8),
                      child: ListTile(
                        title: Text(
                          'Bill #${b['bill_id']}',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Date: ${b['bill_date']}\n'
                          'Total: ₹${b['total_amount']}  | GST: ₹${b['gst_amount']}',
                        ),
                        trailing: Icon(Icons.receipt_long),
                       onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => BillInvoicePage(
        billId: b['bill_id'],
      ),
    ),
  );
},


                      ),
                    );
                  },
                ),
    );
  }
}
