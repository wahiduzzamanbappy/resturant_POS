import 'package:flutter/material.dart';
import 'package:supershop_app/data/restaurant_store.dart';
import 'package:supershop_app/shared/widgets/summary_line.dart';

class ReceiptPreview extends StatelessWidget {
  const ReceiptPreview({super.key, required this.store});
  final RestaurantStore store;
  RestaurantStore get s => store;
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('RECEIPT PREVIEW',
                  style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 18),
              Text(s.restaurant,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w900)),
              if (s.address.isNotEmpty)
                Text(s.address, textAlign: TextAlign.center),
              if (s.phone.isNotEmpty)
                Text(s.phone, textAlign: TextAlign.center),
              const Divider(height: 28),
              const Text('SALES RECEIPT',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              SummaryLine('Invoice', 'SAMPLE-001'),
              SummaryLine('Cashier', s.cashierName),
              SummaryLine('Order Type', 'Dine-in'),
              SummaryLine('Sample meal × 2', money(100000)),
              SummaryLine('VAT', money(Bill(100000, 0, s.vatBps).vat)),
              const Divider(),
              SummaryLine('Total BDT', money(Bill(100000, 0, s.vatBps).total),
                  strong: true),
              const SizedBox(height: 14),
              if (s.showQrOnReceipt)
                Container(
                  height: 92,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Center(
                      child: Text(
                          'QR code appears on supported printers and PDF receipts',
                          textAlign: TextAlign.center)),
                ),
              const SizedBox(height: 14),
              Text(s.footer, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text('${s.paperWidth} mm • ${s.printMode}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
      );
}
