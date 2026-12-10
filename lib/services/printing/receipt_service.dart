import 'package:printing/printing.dart';
import 'package:supershop_app/data/restaurant_store.dart';
import 'package:supershop_app/services/printing/bluetooth_printer.dart';
import 'package:supershop_app/services/printing/receipt_text.dart';
import 'package:supershop_app/services/printing/pdf_receipt.dart';

Future<void> printOrder(RestaurantStore s, Map<String, dynamic> o,
    {bool kitchen = false, bool forcePdf = false}) async {
  if (!kitchen && o['status'] != 'Paid') {
    throw StateError('Only paid orders can print a sales receipt');
  }
  if (['Cancelled', 'Refunded'].contains(o['status'])) {
    throw StateError('Cancelled orders cannot be printed');
  }
  if (!forcePdf && s.printMode == 'Bluetooth') {
    await bluetoothPrint(s, receiptLines(s, o, kitchen: kitchen),
        qrData: !kitchen && s.showQrOnReceipt
            ? (o['receiptQr'] ?? s.receiptQr(o)).toString()
            : null);
    return;
  }

  await Printing.layoutPdf(
      onLayout: (_) => buildReceiptPdf(s, o, kitchen: kitchen),
      name: '${o['id']}-${kitchen ? 'kot' : 'receipt'}.pdf');
}
