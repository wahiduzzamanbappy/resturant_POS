import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:supershop_app/data/restaurant_store.dart';
import 'package:supershop_app/services/printing/bluetooth_printer.dart';
import 'package:supershop_app/services/printing/receipt_text.dart';
import 'package:supershop_app/services/printing/pdf_receipt.dart';

Future<void> printOrder(
  RestaurantStore s,
  Map<String, dynamic> o, {
  BuildContext? context,
  bool kitchen = false,
  bool forcePdf = false,
}) async {
  if (!kitchen && o['status'] != 'Paid') {
    throw StateError('Only paid orders can print a sales receipt');
  }

  if (['Cancelled', 'Refunded'].contains(o['status'])) {
    throw StateError('Cancelled orders cannot be printed');
  }

  // Kitchen tickets keep the current automatic behavior.
  // Guest bills allow the operator to edit date and time before printing.
  DateTime selectedPrintTime = DateTime.now();

  if (!kitchen && context != null) {
    final now = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Select Print Date',
    );

    if (selectedDate == null || !context.mounted) return;

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
      helpText: 'Select Print Time',
    );

    if (selectedTime == null || !context.mounted) return;

    selectedPrintTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
      now.second,
    );
  }

  if (!forcePdf && s.printMode == 'Bluetooth') {
    await bluetoothPrint(
      s,
      receiptLines(
        s,
        o,
        kitchen: kitchen,
        printTime: selectedPrintTime,
      ),
      qrData: !kitchen && s.showQrOnReceipt
          ? (o['receiptQr'] ?? s.receiptQr(o)).toString()
          : null,
    );
    return;
  }

  await Printing.layoutPdf(
    onLayout: (_) => buildReceiptPdf(
      s,
      o,
      kitchen: kitchen,
      printTime: selectedPrintTime,
    ),
    name: '${o['id']}-${kitchen ? 'kot' : 'receipt'}.pdf',
  );
}
