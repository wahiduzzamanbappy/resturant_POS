import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:supershop_app/data/restaurant_store.dart';

Future<Uint8List> buildReceiptPdf(RestaurantStore s, Map<String, dynamic> o,
    {bool kitchen = false}) async {
  final doc = pw.Document();
  final width = s.paperWidth * PdfPageFormat.mm;
  final format = PdfPageFormat(width, 297 * PdfPageFormat.mm,
      marginAll: 3 * PdfPageFormat.mm);
  final b = s.bill(o);
  final bin = (o['bin'] ?? '').toString().trim();
  final qrData = (o['receiptQr'] ?? s.receiptQr(o)).toString();

  doc.addPage(
    pw.MultiPage(
      pageFormat: format,
      build: (_) => [
        pw.Center(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text((o['restaurant'] ?? s.restaurant).toString(),
                  style: pw.TextStyle(
                      fontSize: 16, fontWeight: pw.FontWeight.bold)),
              if ((o['address'] ?? s.address).toString().isNotEmpty)
                pw.Text((o['address'] ?? s.address).toString(),
                    textAlign: pw.TextAlign.center),
              if ((o['phone'] ?? s.phone).toString().isNotEmpty)
                pw.Text((o['phone'] ?? s.phone).toString(),
                    textAlign: pw.TextAlign.center),
              pw.SizedBox(height: 6),
              pw.Text(kitchen ? 'KITCHEN ORDER TICKET' : 'SALES RECEIPT',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ],
          ),
        ),
        pw.Divider(),
        if (kitchen)
          pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [pw.Text('Invoice:'), pw.Text(o['id'].toString())]),
        pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [pw.Text('Order Type:'), pw.Text(o['type'].toString())]),
        if ((o['table'] ?? '').toString().isNotEmpty)
          pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [pw.Text('Table:'), pw.Text(o['table'].toString())]),
        if (!kitchen &&
            (o['cashierName'] ??
                    (o['status'] == 'Paid' ? 'Unknown cashier' : s.cashierName))
                .toString()
                .isNotEmpty)
          pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Cashier:'),
                pw.Text((o['cashierName'] ??
                        (o['status'] == 'Paid'
                            ? 'Unknown cashier'
                            : s.cashierName))
                    .toString())
              ]),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.Text('Date:'),
          pw.Text((o['paidAt'] ?? o['created'])
              .toString()
              .replaceFirst('T', ' ')
              .split('.')
              .first)
        ]),
        if (!kitchen) ...[
          pw.Text('BIN NO: ${bin.isEmpty ? 'Applied' : bin}'),
          pw.Text('Number of Guest: ${o['guestCount'] ?? 1}'),
        ],
        pw.SizedBox(height: 8),
        pw.Table(
          border: const pw.TableBorder(
              horizontalInside: pw.BorderSide(width: .4),
              bottom: pw.BorderSide(width: .5),
              top: pw.BorderSide(width: .5)),
          columnWidths: {
            0: const pw.FlexColumnWidth(3),
            1: const pw.FlexColumnWidth(1),
            if (!kitchen) 2: const pw.FlexColumnWidth(2),
          },
          children: [
            pw.TableRow(children: [
              pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text('Item',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
              pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text('Qty',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      textAlign: pw.TextAlign.center)),
              if (!kitchen)
                pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text('Amount',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        textAlign: pw.TextAlign.right)),
            ]),
            ...s.lines(o).map((l) => pw.TableRow(children: [
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: pw.Text(l['name'].toString())),
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: pw.Text('${l['qty']}',
                          textAlign: pw.TextAlign.center)),
                  if (!kitchen)
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: pw.Text(
                          ((l['qty'] as int) * (l['price'] as int) / 100)
                              .toStringAsFixed(2),
                          textAlign: pw.TextAlign.right),
                    ),
                ]))
          ],
        ),
        if ((o['note'] ?? '').toString().isNotEmpty) ...[
          pw.SizedBox(height: 6),
          pw.Text('Note: ${o['note']}'),
        ],
        if (!kitchen) ...[
          pw.SizedBox(height: 8),
          pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Subtotal'),
                pw.Text((b.subtotal / 100).toStringAsFixed(2))
              ]),
          pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Discount'),
                pw.Text((b.discount / 100).toStringAsFixed(2))
              ]),
          pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('VAT (${(o['vatBps'] as int? ?? s.vatBps) / 100}%)'),
                pw.Text((b.vat / 100).toStringAsFixed(2))
              ]),
          pw.Divider(),
          pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('TOTAL',
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 16)),
                pw.Text((b.total / 100).toStringAsFixed(2),
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 16))
              ]),
          pw.Divider(),
          pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Payment'),
                pw.Text((o['payment'] ?? '').toString())
              ]),
          pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Received'),
                pw.Text(((o['received'] as int? ?? 0) / 100).toStringAsFixed(2))
              ]),
          pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Change'),
                pw.Text(((o['change'] as int? ?? 0) / 100).toStringAsFixed(2))
              ]),
          pw.SizedBox(height: 10),
          if (s.showQrOnReceipt)
            pw.Center(
              child: pw.Column(
                children: [
                  pw.BarcodeWidget(
                      barcode: pw.Barcode.qrCode(),
                      data: qrData,
                      width: 70,
                      height: 70),
                  pw.SizedBox(height: 4),
                  pw.Text('Scan order info',
                      style: const pw.TextStyle(fontSize: 9)),
                ],
              ),
            ),
          pw.SizedBox(height: 8),
          pw.Center(
              child: pw.Text((o['footer'] ?? s.footer).toString(),
                  textAlign: pw.TextAlign.center)),
          pw.SizedBox(height: 4),
          pw.Center(
              child: pw.Text('Developed by : http://giantssoft.com/',
                  style: const pw.TextStyle(fontSize: 7),
                  maxLines: 1,
                  textAlign: pw.TextAlign.center)),
        ]
      ],
    ),
  );
  return doc.save();
}
