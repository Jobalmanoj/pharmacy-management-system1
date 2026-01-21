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
import '../user_management/user_management_page.dart';

class DashboardPage extends StatelessWidget {
  final Map<String, dynamic> user;

  const DashboardPage({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String role = user['role'];

    return Scaffold(
      appBar: AppBar(title: Text('Dashboard')),
      body: Row(
        children: [
          // ================= LEFT GREEN MENU =================
          Container(
            width: 260,
            color: Color(0xFFE8F5E9), // light green
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // -------- MASTERS DROPDOWN --------
                ExpansionTile(
                  title: Text(
                    'Masters',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  children: [
                    _menuItem(context, 'Category Master', CategoryMasterPage()),
                    _menuItem(context, 'Unit Master', UnitMasterPage()),
                    _menuItem(context, 'Rack Master', RackMasterPage()),
                    _menuItem(context, 'GST Master', GstMasterPage()),
                    _menuItem(context, 'Product Master', ProductMasterPage()),
                  ],
                ),

                const SizedBox(height: 12),

                _menuItem(context, 'Purchase Entry', PurchaseEntryPage()),
                _menuItem(context, 'Stock / Inventory', StockPage()),
                _menuItem(context, 'Billing', BillingPage()),
                _menuItem(context, 'Bill History', BillHistoryPage()),

                if (role == 'Admin')
                  _menuItem(context, 'User Management', UserManagementPage()),
              ],
            ),
          ),

          // ================= RIGHT WHITE AREA =================
          Expanded(child: Container(color: Colors.white)),
        ],
      ),
    );
  }
  Widget _menuItem(BuildContext context, String title, Widget page) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          color: Colors.black87,
        ),
      ),
    ),
  );
}

}
