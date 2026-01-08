import 'package:flutter/material.dart';
import '../services/api_service.dart';



class RackMasterPage extends StatefulWidget {
  @override
  State<RackMasterPage> createState() => _RackMasterPageState();
}

class _RackMasterPageState extends State<RackMasterPage> {
  final TextEditingController rackController = TextEditingController();
  String status = 'Active';
  List<dynamic> racks = [];

  @override
  void initState() {
    super.initState();
    loadRacks();
  }

  Future<void> loadRacks() async {
    racks = await ApiService.getRacks();
    setState(() {});
  }

  Future<void> saveRack() async {
    if (rackController.text.isEmpty) return;

    bool success = await ApiService.addRack(
      rackController.text,
      status,
    );

    if (success) {
      rackController.clear();
      await loadRacks();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Rack saved')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Rack Master')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: rackController,
              decoration: InputDecoration(
                labelText: 'Rack Number',
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: status,
              items: const [
                DropdownMenuItem(value: 'Active', child: Text('Active')),
                DropdownMenuItem(value: 'Inactive', child: Text('Inactive')),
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
              onPressed: saveRack,
              child: Text('Save Rack'),
            ),

            SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: racks.length,
                itemBuilder: (context, index) {
                  return Card(
                    child: ListTile(
                      title: Text(racks[index]['rack_number']),
                      subtitle: Text(racks[index]['status']),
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
