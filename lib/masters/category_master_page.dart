import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CategoryMasterPage extends StatefulWidget {
  @override
  State<CategoryMasterPage> createState() => _CategoryMasterPageState();
}

class _CategoryMasterPageState extends State<CategoryMasterPage> {
  final TextEditingController nameController = TextEditingController();
  String status = 'Active';
  List categories = [];

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    categories = await ApiService.getCategories();
    setState(() {});
  }

  Future<void> saveCategory() async {
    if (nameController.text.isEmpty) return;

    bool ok = await ApiService.addCategory(
      nameController.text,
      status,
    );

    if (ok) {
      nameController.clear();
      await loadCategories();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Category saved')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Category Master'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Category Name',
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 10),

            DropdownButtonFormField(
              value: status,
              items: const [
                DropdownMenuItem(value: 'Active', child: Text('Active')),
                DropdownMenuItem(value: 'Inactive', child: Text('Inactive')),
              ],
              onChanged: (v) => setState(() => status = v.toString()),
              decoration: InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 15),

            ElevatedButton(
              onPressed: saveCategory,
              child: Text('Save Category'),
            ),

            SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  return Card(
                    child: ListTile(
                      title: Text(categories[index]['category_name']),
                      subtitle: Text(categories[index]['status']),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
