import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class InvoicePdf {
  static Future<void> generate(List items) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'PHARMACY BILL',
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 10),

              pw.Text('Bill No: ${items[0]['bill_no']}'),
              pw.Text('Date: ${items[0]['bill_date']}'),

              pw.Divider(),

              pw.Table.fromTextArray(
                headers: ['Product', 'Qty', 'Rate', 'Total'],
                data: items.map((i) {
                  return [
                    i['product_name'],
                    i['quantity'].toString(),
                    i['price'].toString(),
                    i['total'].toString(),
                  ];
                }).toList(),
              ),

              pw.SizedBox(height: 20),

              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'Grand Total: ₹${items[0]['total_amount']}',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }
}
