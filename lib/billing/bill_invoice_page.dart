import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/invoice_pdf.dart';

class BillInvoicePage extends StatefulWidget {
  final int billId;

  BillInvoicePage({required this.billId});

  @override
  State<BillInvoicePage> createState() => _BillInvoicePageState();
}

class _BillInvoicePageState extends State<BillInvoicePage> {
  List items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadInvoice();
  }

  Future<void> loadInvoice() async {
    items = await ApiService.getBillDetails(widget.billId);
    loading = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Invoice')),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? Center(child: Text('No invoice data'))
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bill No: ${items[0]['bill_no']}',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text('Date: ${items[0]['bill_date']}'),
                      SizedBox(height: 10),

                      Divider(),

                      Expanded(
                        child: ListView.builder(
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final i = items[index];
                            return ListTile(
                              title: Text(i['product_name']),
                              subtitle: Text(
                                'Qty: ${i['quantity']}  | Rate: ₹${i['price']}',
                              ),
                              trailing: Text(
                                '₹${i['total']}',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            );
                          },
                        ),
                      ),

                      Divider(),

                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Grand Total: ₹${items[0]['total_amount']}',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),

                      SizedBox(height: 16),

                      ElevatedButton.icon(
                        icon: Icon(Icons.print),
                        label: Text('Print / Save Invoice'),
                        onPressed: () {
                          InvoicePdf.generate(items);
                        },
                      ),
                    ],
                  ),
                ),
    );
  }
}
