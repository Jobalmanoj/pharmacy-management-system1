import 'package:flutter/material.dart';
import '../services/api_service.dart';

class GstMasterPage extends StatefulWidget {
  @override
  State<GstMasterPage> createState() => _GstMasterPageState();
}

class _GstMasterPageState extends State<GstMasterPage> {
  final TextEditingController gstController = TextEditingController();
  String status = 'Active';
  List<dynamic> gstList = [];

  @override
  void initState() {
    super.initState();
    loadGst();
  }

  Future<void> loadGst() async {
    gstList = await ApiService.getGst();
    setState(() {});
  }

  Future<void> saveGst() async {
    if (gstController.text.isEmpty) return;

    bool success = await ApiService.addGst(
      int.parse(gstController.text),
      status,
    );

    if (success) {
      gstController.clear();
      await loadGst();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('GST saved')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('GST Master')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: gstController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'GST Percentage',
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
              onPressed: saveGst,
              child: Text('Save GST'),
            ),

            SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: gstList.length,
                itemBuilder: (context, index) {
                  return Card(
                    child: ListTile(
                      title:
                          Text('${gstList[index]['gst_percentage']} %'),
                      subtitle: Text(gstList[index]['status']),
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
