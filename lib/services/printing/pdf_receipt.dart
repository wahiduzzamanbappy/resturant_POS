import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:supershop_app/data/restaurant_store.dart';

Future<Uint8List> buildReceiptPdf(
  RestaurantStore s,
  Map<String, dynamic> o, {
  bool kitchen = false,
  DateTime? printTime,
}) async {
  final doc = pw.Document();
  final pageWidth = s.paperWidth * PdfPageFormat.mm;

  final format = PdfPageFormat(
    pageWidth,
    297 * PdfPageFormat.mm,
    marginLeft: 3 * PdfPageFormat.mm,
    marginRight: 3 * PdfPageFormat.mm,
    marginTop: 3 * PdfPageFormat.mm,
    marginBottom: 3 * PdfPageFormat.mm,
  );

  final bill = s.bill(o);
  final bin = (o['bin'] ?? '').toString().trim();
  final qrData = (o['receiptQr'] ?? s.receiptQr(o)).toString();

  final dashRule = s.paperWidth <= 58
      ? '--------------------------------------------------------------------'
      : '-------------------------------------------------------------------------------------------------';

  const normalStyle = pw.TextStyle(fontSize: 8);
  const smallStyle = pw.TextStyle(fontSize: 7.5);

  const headerStyle = pw.TextStyle(
    fontSize: 7.5,
    fontWeight: pw.FontWeight.bold,
  );

  const dashStyle = pw.TextStyle(
    fontSize: 6.5,
    color: PdfColors.black,
  );

  // Table label and number: large and bold.
  const tableStyle = pw.TextStyle(
    fontSize: 14,
    fontWeight: pw.FontWeight.bold,
  );

  String formatDateTime(DateTime value) {
    final d = value.toLocal();

    String two(int n) => n.toString().padLeft(2, '0');

    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final period = d.hour < 12 ? 'AM' : 'PM';

    return '${d.year}-${two(d.month)}-${two(d.day)} '
        '${two(hour)}:${two(d.minute)}:${two(d.second)} $period';
  }

  pw.Widget dashedRule() => pw.SizedBox(
        width: double.infinity,
        child: pw.Text(
          dashRule,
          style: dashStyle,
          maxLines: 1,
          softWrap: false,
        ),
      );

  // Compact information row: label and value stay together.
  pw.Widget compactInfoRow(String label, String value) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          '$label ',
          style: smallStyle,
        ),
        pw.Expanded(
          child: pw.Text(
            value,
            style: smallStyle,
          ),
        ),
      ],
    );
  }

  // Table row: Table:11 with larger bold font and no extra gap.
  pw.Widget tableInfoRow(String value) {
    return pw.Text(
      'Table:$value',
      style: tableStyle,
    );
  }

  // Original information row retained for Kitchen Ticket.
  pw.Widget infoRow(String label, String value) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 1,
          child: pw.Text(label, style: smallStyle),
        ),
        pw.Expanded(
          flex: 1,
          child: pw.Text(
            value,
            style: smallStyle,
            textAlign: pw.TextAlign.left,
          ),
        ),
      ],
    );
  }

  pw.Widget amountRow(String label, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: normalStyle),
        pw.Text(value, style: normalStyle),
      ],
    );
  }

  pw.Widget itemHeader() {
    return pw.Row(
      children: [
        pw.Expanded(
          flex: 40,
          child: pw.Text('Item Name', style: headerStyle),
        ),
        if (!kitchen) ...[
          pw.Expanded(
            flex: 22,
            child: pw.Text(
              'Rate',
              style: headerStyle,
              textAlign: pw.TextAlign.right,
            ),
          ),
          pw.SizedBox(width: 3 * PdfPageFormat.mm),
          pw.Expanded(
            flex: 12,
            child: pw.Text(
              'Qty',
              style: headerStyle,
              textAlign: pw.TextAlign.center,
            ),
          ),
          pw.SizedBox(width: 2 * PdfPageFormat.mm),
          pw.Expanded(
            flex: 26,
            child: pw.Text(
              'Price (Tk.)',
              style: headerStyle,
              textAlign: pw.TextAlign.right,
              maxLines: 1,
            ),
          ),
        ] else
          pw.Expanded(
            flex: 15,
            child: pw.Text(
              'Qty',
              style: headerStyle,
              textAlign: pw.TextAlign.right,
            ),
          ),
      ],
    );
  }

  pw.Widget itemRow(Map<String, dynamic> line) {
    final quantity = (line['qty'] as num?)?.toInt() ?? 0;

    // Price is stored in paisa.
    final rate = ((line['price'] as num?) ?? 0).toDouble() / 100;
    final total = rate * quantity;

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 40,
          child: pw.Text(
            line['name'].toString(),
            style: normalStyle,
          ),
        ),
        if (!kitchen) ...[
          pw.Expanded(
            flex: 22,
            child: pw.Text(
              rate.toStringAsFixed(2),
              style: normalStyle,
              textAlign: pw.TextAlign.right,
            ),
          ),
          pw.SizedBox(width: 3 * PdfPageFormat.mm),
          pw.Expanded(
            flex: 12,
            child: pw.Text(
              '$quantity',
              style: normalStyle,
              textAlign: pw.TextAlign.center,
            ),
          ),
          pw.SizedBox(width: 2 * PdfPageFormat.mm),
          pw.Expanded(
            flex: 26,
            child: pw.Text(
              total.toStringAsFixed(2),
              style: normalStyle,
              textAlign: pw.TextAlign.right,
            ),
          ),
        ] else
          pw.Expanded(
            flex: 15,
            child: pw.Text(
              '$quantity',
              style: normalStyle,
              textAlign: pw.TextAlign.right,
            ),
          ),
      ],
    );
  }

  final itemWidgets = <pw.Widget>[
    itemHeader(),
    dashedRule(),
  ];

  for (final line in s.lines(o)) {
    itemWidgets.add(itemRow(line));
    itemWidgets.add(dashedRule());
  }

  final restaurantName = (o['restaurant'] ?? s.restaurant).toString();
  final address = (o['address'] ?? s.address).toString();
  final phone = (o['phone'] ?? s.phone).toString();

  final rawOrderDate = o['transactionTime'] ?? o['created'] ?? o['paidAt'];

  final parsedOrderDate = DateTime.tryParse(rawOrderDate?.toString() ?? '');

  final orderDate = parsedOrderDate == null
      ? (rawOrderDate ?? '').toString().replaceFirst('T', ' ').split('.').first
      : formatDateTime(parsedOrderDate);

  final printTimeText = formatDateTime(printTime ?? DateTime.now());

  doc.addPage(
    pw.MultiPage(
      pageFormat: format,
      build: (_) => [
        pw.Center(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text(
                restaurantName,
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              if (address.isNotEmpty)
                pw.Text(
                  address,
                  textAlign: pw.TextAlign.center,
                  style: smallStyle,
                ),
              if (phone.isNotEmpty)
                pw.Text(
                  phone,
                  textAlign: pw.TextAlign.center,
                  style: smallStyle,
                ),
              pw.SizedBox(height: 1),
              pw.Text(
                kitchen ? 'KITCHEN ORDER TICKET' : 'Guest Bill',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        dashedRule(),
        if (kitchen) infoRow('Invoice:', (o['id'] ?? '').toString()),
        if ((o['table'] ?? '').toString().isNotEmpty)
          tableInfoRow(o['table'].toString()),
        if (kitchen)
          infoRow('Order Time:', orderDate)
        else
          compactInfoRow('OrderTime:', orderDate),
        if (!kitchen) ...[
          compactInfoRow('PrintTime:', printTimeText),

          // Extra vertical space after Print Time.
          pw.SizedBox(height: 13),

          compactInfoRow(
            'BIN NO:',
            bin.isEmpty ? 'APPLIED' : bin,
          ),
          compactInfoRow(
            'Number of Guest:',
            (o['guestCount'] ?? 1).toString(),
          ),
        ],
        pw.SizedBox(height: 4),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: itemWidgets,
        ),
        if ((o['note'] ?? '').toString().isNotEmpty) ...[
          pw.SizedBox(height: 4),
          pw.Text('Note: ${o['note']}', style: normalStyle),
        ],
        if (!kitchen) ...[
          pw.SizedBox(height: 4),
          amountRow(
            'Subtotal',
            (bill.subtotal / 100).toStringAsFixed(2),
          ),
          amountRow(
            'Discount',
            (bill.discount / 100).toStringAsFixed(2),
          ),
          amountRow(
            'VAT (${((o['vatBps'] as int? ?? s.vatBps) / 100).toStringAsFixed(0)}%)',
            (bill.vat / 100).toStringAsFixed(2),
          ),
          dashedRule(),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'TOTAL',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                (bill.total / 100).toStringAsFixed(2),
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
          dashedRule(),
          amountRow(
            'Payment',
            (o['payment'] ?? '').toString(),
          ),
          amountRow(
            'Received',
            (((o['received'] as num?) ?? 0).toDouble() / 100)
                .toStringAsFixed(2),
          ),
          amountRow(
            'Change',
            (((o['change'] as num?) ?? 0).toDouble() / 100).toStringAsFixed(2),
          ),
          pw.SizedBox(height: 4),
          if (s.showQrOnReceipt) ...[
            pw.Center(
              child: pw.Column(
                children: [
                  pw.BarcodeWidget(
                    barcode: pw.Barcode.qrCode(),
                    data: qrData,
                    width: 65,
                    height: 65,
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text('Scan order info', style: smallStyle),
                ],
              ),
            ),
            pw.SizedBox(height: 4),
          ],
          dashedRule(),
          pw.Center(
            child: pw.Text(
              (o['footer'] ?? s.footer).toString(),
              textAlign: pw.TextAlign.center,
              style: smallStyle,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Center(
            child: pw.Text(
              'Developed by : http://giantssoft.com/',
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(fontSize: 7),
              maxLines: 1,
            ),
          ),
        ],
      ],
    ),
  );

  return doc.save();
}
