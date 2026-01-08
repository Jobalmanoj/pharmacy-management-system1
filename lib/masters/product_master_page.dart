import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ProductMasterPage extends StatefulWidget {
  @override
  State<ProductMasterPage> createState() => _ProductMasterPageState();
}

class _ProductMasterPageState extends State<ProductMasterPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController barcodeController = TextEditingController();

  String status = 'Active';

  List categories = [];
  List units = [];
  List racks = [];
  List gstList = [];
  List products = [];

  dynamic selectedCategory;
  dynamic selectedUnit;
  dynamic selectedRack;
  dynamic selectedGst;

  @override
  void initState() {
    super.initState();
    loadAll();
  }

  // ================= LOAD ALL DATA =================
  Future<void> loadAll() async {
    categories = await ApiService.getCategories();
    units = await ApiService.getUnits();
    racks = await ApiService.getRacks();
    gstList = await ApiService.getGst();
    products = await ApiService.getProducts();
    setState(() {});
  }

  // ================= SAVE PRODUCT =================
  Future<void> saveProduct() async {
    if (nameController.text.isEmpty ||
        barcodeController.text.isEmpty ||
        selectedCategory == null ||
        selectedUnit == null ||
        selectedRack == null ||
        selectedGst == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    bool success = await ApiService.addProduct({
      'product_name': nameController.text,
      'barcode': barcodeController.text,
      'category_id': selectedCategory,
      'unit_id': selectedUnit,
      'rack_id': selectedRack,
      'gst_id': selectedGst,
      'status': status,
    });

    if (success) {
      nameController.clear();
      barcodeController.clear();
      selectedCategory = null;
      selectedUnit = null;
      selectedRack = null;
      selectedGst = null;
      status = 'Active';

      await loadAll();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Product saved')),
      );
    }
  }

  // ================= DROPDOWN BUILDER =================
  DropdownButtonFormField buildDropdown({
    required String label,
    required List list,
    required String displayKey,
    required String valueKey,
    required Function(dynamic) onChanged,
  }) {
    return DropdownButtonFormField(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
      ),
      value: null,
      items: list
          .map(
            (e) => DropdownMenuItem(
              value: e[valueKey],
              child: Text(e[displayKey].toString()),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }

  // ================= EDIT PRODUCT =================
  void openEditDialog(Map product) {
    final nameCtrl =
        TextEditingController(text: product['product_name']);
    final barcodeCtrl =
        TextEditingController(text: product['barcode']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Edit Product'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(labelText: 'Product Name'),
            ),
            TextField(
              controller: barcodeCtrl,
              decoration: InputDecoration(labelText: 'Barcode'),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: Text('Update'),
            onPressed: () async {
              await ApiService.updateProduct({
                'product_id': product['product_id'],
                'product_name': nameCtrl.text,
                'barcode': barcodeCtrl.text,
              });

              Navigator.pop(context);
              await loadAll();
            },
          ),
        ],
      ),
    );
  }

  // ================= DELETE PRODUCT =================
  void confirmDelete(int productId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete Product'),
        content: Text(
          'Are you sure?\nThis will deactivate the product.',
        ),
        actions: [
          TextButton(
            child: Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text('Delete'),
            onPressed: () async {
              await ApiService.deleteProduct(productId);
              Navigator.pop(context);
              await loadAll();
            },
          ),
        ],
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Product Master')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Product Name',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),

            TextField(
              controller: barcodeController,
              decoration: InputDecoration(
                labelText: 'Barcode',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),

            buildDropdown(
              label: 'Category',
              list: categories,
              displayKey: 'category_name',
              valueKey: 'category_id',
              onChanged: (v) => selectedCategory = v,
            ),
            SizedBox(height: 10),

            buildDropdown(
              label: 'Unit',
              list: units,
              displayKey: 'unit_name',
              valueKey: 'unit_id',
              onChanged: (v) => selectedUnit = v,
            ),
            SizedBox(height: 10),

            buildDropdown(
              label: 'Rack',
              list: racks,
              displayKey: 'rack_number',
              valueKey: 'rack_id',
              onChanged: (v) => selectedRack = v,
            ),
            SizedBox(height: 10),

            buildDropdown(
              label: 'GST',
              list: gstList,
              displayKey: 'gst_percentage',
              valueKey: 'gst_id',
              onChanged: (v) => selectedGst = v,
            ),
            SizedBox(height: 10),

            DropdownButtonFormField(
              value: status,
              items: const [
                DropdownMenuItem(value: 'Active', child: Text('Active')),
                DropdownMenuItem(value: 'Inactive', child: Text('Inactive')),
              ],
              onChanged: (v) => setState(() => status = v!),
              decoration: InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: saveProduct,
              child: Text('Save Product'),
            ),

            SizedBox(height: 30),

            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final p = products[index];
                return Card(
                  child: ListTile(
                    title: Text(p['product_name']),
                    subtitle: Text(
                      'Barcode: ${p['barcode']} | GST: ${p['gst_percentage']}%',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => openEditDialog(p),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => confirmDelete(p['product_id']),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
