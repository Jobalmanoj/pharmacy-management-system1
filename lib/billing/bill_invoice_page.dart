import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/thermal_invoice_pdf.dart';

class BillInvoicePage extends StatefulWidget {
  final int billId;

  const BillInvoicePage({required this.billId});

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
    if (loading) {
      return Scaffold(
        appBar: AppBar(title: Text('PHARMACY BILL')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('PHARMACY BILL')),
        body: Center(child: Text('No invoice data')),
      );
    }

    final header = items[0];

    return Scaffold(
      appBar: AppBar(title: Text('')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= HEADER =================
            Text(
              'INVOICE',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),

            Text('Bill No: ${header['bill_no']}'),
            Text('Date: ${header['bill_date']}'),

            if (header['customer_name'] != null)
              Text('Customer: ${header['customer_name']}'),

            if (header['mobile'] != null) Text('Mobile: ${header['mobile']}'),

            if (header['doctor_name'] != null)
              Text('Doctor: ${header['doctor_name']}'),

            SizedBox(height: 10),
            Divider(),

            // ================= ITEMS =================
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final i = items[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      i['product_name'],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Batch: ${i['batch_no']} | Qty: ${i['quantity']} | Rate: ₹${i['price']}',
                    ),
                    trailing: Text(
                      '₹${i['total']}',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                },
              ),
            ),

            Divider(),

            // ================= TOTALS =================
            _row('Sub Total', header['total_amount']),
            _row('Discount', header['discount_amount'] ?? 0),
            _row('GST', header['gst_amount']),
            _row('Sales Tax', header['sales_tax_amount'] ?? 0),
            Divider(),
            _row(
              'Net Amount',
              header['net_amount'] ?? header['total_amount'],
              bold: true,
            ),

            SizedBox(height: 16),

            // ================= PRINT =================
            ElevatedButton.icon(
              icon: Icon(Icons.print),
              label: Text('Thermal Print'),
              onPressed: () {
                ThermalInvoicePdf.generate(items);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, dynamic value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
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
            '₹${value.toString()}',
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
