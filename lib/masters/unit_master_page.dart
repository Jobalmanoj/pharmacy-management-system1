import 'package:flutter/material.dart';
import '../services/api_service.dart';

class UnitMasterPage extends StatefulWidget {
  @override
  State<UnitMasterPage> createState() => _UnitMasterPageState();
}

class _UnitMasterPageState extends State<UnitMasterPage> {
  final TextEditingController unitController = TextEditingController();
  String status = 'Active';
  List<dynamic> units = [];

  @override
  void initState() {
    super.initState();
    loadUnits();
  }

  Future<void> loadUnits() async {
    units = await ApiService.getUnits();
    setState(() {});
  }

  Future<void> saveUnit() async {
    if (unitController.text.isEmpty) return;

    bool success = await ApiService.addUnit(
      unitController.text,
      status,
    );

    if (success) {
      unitController.clear();
      await loadUnits();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unit saved')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Unit Master')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: unitController,
              decoration: InputDecoration(
                labelText: 'Unit Name',
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: status,
              items: const [
                DropdownMenuItem(
                  value: 'Active',
                  child: Text('Active'),
                ),
                DropdownMenuItem(
                  value: 'Inactive',
                  child: Text('Inactive'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  status = value!;
                });
              },
              decoration: InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: saveUnit,
              child: Text('Save Unit'),
            ),

            SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: units.length,
                itemBuilder: (context, index) {
                  return Card(
                    child: ListTile(
                      title: Text(units[index]['unit_name']),
                      subtitle: Text(units[index]['status']),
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
