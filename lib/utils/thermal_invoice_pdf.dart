import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ThermalInvoicePdf {
  static Future<void> generate(List items) async {
    final pdf = pw.Document();

    final header = items[0];

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          58 * PdfPageFormat.mm,
          double.infinity,
          marginAll: 5,
        ),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  'VIMPTECH DEMO',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.Center(child: pw.Text('Medical Store')),
              pw.Divider(),

              pw.Text('Bill No : ${header['bill_no']}'),
              pw.Text('Date   : ${header['bill_date']}'),

              if (header['customer_name'] != null)
                pw.Text('Customer: ${header['customer_name']}'),

              if (header['mobile'] != null)
                pw.Text('Mobile  : ${header['mobile']}'),

              pw.Divider(),

              // ITEMS HEADER
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Item'),
                  pw.Text('Amt'),
                ],
              ),
              pw.Divider(),

              ...items.map((i) {
                return pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(i['product_name'],
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          '${i['quantity']} x ${i['price']}',
                          style: pw.TextStyle(fontSize: 9),
                        ),
                        pw.Text('₹${i['total']}'),
                      ],
                    ),
                    pw.SizedBox(height: 3),
                  ],
                );
              }),

              pw.Divider(),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Sub Total'),
                  pw.Text('₹${header['total_amount']}'),
                ],
              ),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Discount'),
                  pw.Text('₹${header['discount_amount'] ?? 0}'),
                ],
              ),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('GST'),
                  pw.Text('₹${header['gst_amount']}'),
                ],
              ),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Sales Tax'),
                  pw.Text('₹${header['sales_tax_amount'] ?? 0}'),
                ],
              ),

              pw.Divider(),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'NET AMOUNT',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(
                    '₹${header['net_amount'] ?? header['total_amount']}',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),

              pw.SizedBox(height: 10),
              pw.Center(child: pw.Text('Thank You!')),
              pw.Center(child: pw.Text('Get Well Soon')),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }
}
