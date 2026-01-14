import 'package:flutter/material.dart';
import '../services/api_service.dart';

class PaymentVoucherPage extends StatefulWidget {
  @override
  State<PaymentVoucherPage> createState() => _PaymentVoucherPageState();
}

class _PaymentVoucherPageState extends State<PaymentVoucherPage> {
  List suppliers = [];
  List purchases = [];

  int? selectedSupplierId;
  String paymentMode = 'Cash';

  final TextEditingController narrationController =
      TextEditingController(text: 'Purchase payment');

  Map<int, double> payAmounts = {};

  bool loading = false;

  @override
  void initState() {
    super.initState();
    loadSuppliers();
  }

  // ================= LOAD SUPPLIERS =================
  Future<void> loadSuppliers() async {
    suppliers = await ApiService.getSuppliers();
    setState(() {});
  }

  // ================= LOAD PENDING PURCHASES =================
  Future<void> loadPendingPurchases(int supplierId) async {
    loading = true;
    purchases = await ApiService.getPendingPurchases(supplierId);
    payAmounts.clear();
    loading = false;
    setState(() {});
  }

  // ================= TOTAL PAID =================
  double get totalPaid =>
      payAmounts.values.fold(0, (sum, v) => sum + v);

  // ================= SAVE VOUCHER =================
  void saveVoucher() async {
    final items = payAmounts.entries
        .where((e) => e.value > 0)
        .map((e) => {
              'purchase_id': e.key,
              'pay_amount': e.value,
            })
        .toList();

    if (selectedSupplierId == null || items.isEmpty) {
      _toast('Select supplier and enter payment');
      return;
    }

    final success = await ApiService.savePaymentVoucher({
      'supplier_id': selectedSupplierId,
      'payment_mode': paymentMode,
      'narration': narrationController.text,
      'items': items,
    });

    if (success) {
      _toast('Payment voucher saved');
      Navigator.pop(context);
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Purchase Payment Voucher')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // -------- SUPPLIER --------
            DropdownButtonFormField<int>( 
              decoration: InputDecoration(
                labelText: 'Supplier',
                border: OutlineInputBorder(),
              ),
              items: suppliers
                  .map<DropdownMenuItem<int>>(
                    (s) => DropdownMenuItem(
                      value: s['supplier_id'],
                      child: Text(s['supplier_name']),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                selectedSupplierId = v;
                if (v != null) loadPendingPurchases(v);
              },
            ),

            const SizedBox(height: 12),

            // -------- PAYMENT MODE --------
            DropdownButtonFormField<String>(
              value: paymentMode,
              decoration: InputDecoration(
                labelText: 'Payment Mode',
                border: OutlineInputBorder(),
              ),
              items: ['Cash', 'Bank', 'UPI']
                  .map(
                    (m) => DropdownMenuItem(
                      value: m,
                      child: Text(m),
                    ),
                  )
                  .toList(),
              onChanged: (v) => paymentMode = v!,
            ),

            const SizedBox(height: 12),

            // -------- NARRATION --------
            TextField(
              controller: narrationController,
              decoration: InputDecoration(
                labelText: 'Narration',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            // -------- PENDING PURCHASES --------
            if (loading)
              Center(child: CircularProgressIndicator())
            else if (purchases.isEmpty)
              Center(child: Text('No pending purchases'))
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pending Purchase Invoices',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  ...purchases.map((p) {
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(
                          'Invoice: ${p['invoice_no']}',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Date: ${p['invoice_date']}\n'
                          'Balance: ₹${p['balance_amount']}',
                        ),
                        trailing: SizedBox(
                          width: 110,
                          child: TextField(
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Pay',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (v) {
                              final amt = double.tryParse(v) ?? 0;
                              if (amt <= p['balance_amount']) {
                                payAmounts[p['purchase_id']] = amt;
                              } else {
                                _toast('Amount exceeds balance');
                              }
                              setState(() {});
                            },
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),

            const SizedBox(height: 20),

            // -------- TOTAL --------
            if (totalPaid > 0)
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Paid',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '₹${totalPaid.toStringAsFixed(2)}',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // -------- SAVE --------
            ElevatedButton(
              onPressed: saveVoucher,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(14),
              ),
              child: Text(
                'Save Voucher',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }
}
