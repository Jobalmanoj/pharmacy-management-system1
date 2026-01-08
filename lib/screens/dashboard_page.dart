import 'package:flutter/material.dart';
import '../masters/category_master_page.dart';
import '../masters/unit_master_page.dart';
import '../masters/rack_master_page.dart';
import '../masters/gst_master_page.dart';
import '../masters/product_master_page.dart';
import '../purchase/purchase_entry_page.dart';
import '../stock/stock_page.dart';
import '../billing/billing_page.dart';
import '../billing/bill_history_page.dart';









class DashboardPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard'),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Dashboard (will be built later)',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CategoryMasterPage(),
                  ),
                );
              },
              child: Text('Category Master'),
            ),

            SizedBox(height: 10),

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UnitMasterPage(),
                  ),
                );
              },
              child: Text('Unit Master'),
            ),
              ElevatedButton(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RackMasterPage()),
      );
    },
    child: Text('Rack Master'),
  ),
  ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GstMasterPage()),
    );
  },
  child: Text('GST Master'),
),
ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductMasterPage()),
    );
  },
  child: Text('Product Master'),
),
ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PurchaseEntryPage()),
    );
  },
  child: Text('Purchase Entry'),
),
ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => StockPage()),
    );
  },
  child: Text('Stock / Inventory'),
),
ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BillingPage(),
      ),
    );
  },
  child: Text('Billing'),
),
ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BillHistoryPage()),
    );
  },
  child: Text('Bill History'),
),








          ],
        ),
      ),
    );
  }
}
