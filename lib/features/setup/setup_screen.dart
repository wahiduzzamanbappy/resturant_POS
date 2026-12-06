import 'package:flutter/material.dart';
import 'package:supershop_app/features/workspace/workspace_controller.dart';
import 'package:supershop_app/data/restaurant_store.dart';
import 'package:supershop_app/services/printing/bluetooth_printer.dart';
import 'package:supershop_app/features/setup/widgets/receipt_preview.dart';

class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key, required this.controller});
  final WorkspaceController controller;
  Widget setupField(String label, String value, ValueChanged<String> setter) =>
      ListTile(
        title: Text(label),
        subtitle: Text(value.isEmpty ? 'Not configured' : value),
        onTap: () async {
          final v = await controller.prompt(label, value);
          if (v != null && controller.mounted)
            await controller.change(() => setter(v.trim()));
        },
      );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) {
          final fieldWidgets = <Widget>[
            Text('Restaurant setup',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text(
                'Configure restaurant profile, cashier, printer and receipt behavior.'),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  setupField('Restaurant name', controller.s.restaurant, (v) {
                    if (v.isEmpty)
                      throw StateError('Restaurant name is required');
                    controller.s.restaurant = v;
                  }),
                  setupField('Address', controller.s.address,
                      (v) => controller.s.address = v),
                  setupField('Phone / Mobile', controller.s.phone,
                      (v) => controller.s.phone = v),
                  setupField('Cashier name', controller.s.cashierName, (v) {
                    if (v.isEmpty) throw StateError('Cashier name is required');
                    controller.s.cashierName = v;
                  }),
                  setupField('Receipt footer', controller.s.footer,
                      (v) => controller.s.footer = v),
                  ListTile(
                    title: const Text('Default VAT rate (%)'),
                    subtitle: Text(
                        '${controller.s.vatBps / 100}% • applied to new orders'),
                    onTap: () async {
                      final v = await controller.prompt('VAT percentage',
                          (controller.s.vatBps / 100).toStringAsFixed(2),
                          numeric: true);
                      if (v == null) return;
                      final n = parseMoney(v);
                      if (n == null || n > 10000)
                        return controller
                            .message('VAT must be between 0 and 100%');
                      await controller.change(() => controller.s.vatBps = n);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Printer setup',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<int>(
                      value: controller.s.paperWidth,
                      decoration:
                          const InputDecoration(labelText: 'Paper width'),
                      items: const [
                        DropdownMenuItem(value: 58, child: Text('58 mm')),
                        DropdownMenuItem(value: 80, child: Text('80 mm')),
                      ],
                      onChanged: (v) {
                        if (v != null)
                          controller.change(() => controller.s.paperWidth = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: controller.s.printMode,
                      decoration:
                          const InputDecoration(labelText: 'Print method'),
                      items: const [
                        DropdownMenuItem(
                            value: 'System PDF',
                            child: Text('System PDF / printer dialog')),
                        DropdownMenuItem(
                            value: 'Bluetooth',
                            child: Text('Android Bluetooth ESC/POS')),
                      ],
                      onChanged: (v) {
                        if (v != null)
                          controller.change(() => controller.s.printMode = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Selected Bluetooth printer'),
                      subtitle: Text(controller.s.printerAddress.isEmpty
                          ? 'Not selected'
                          : controller.s.printerAddress),
                      trailing: OutlinedButton(
                          onPressed: controller.choosePrinter,
                          child: const Text('Select')),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Auto print after payment'),
                      value: controller.s.autoPrint,
                      onChanged: (v) =>
                          controller.change(() => controller.s.autoPrint = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Show QR code on receipt'),
                      value: controller.s.showQrOnReceipt,
                      onChanged: (v) => controller
                          .change(() => controller.s.showQrOnReceipt = v),
                    ),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton(
                          onPressed: () async {
                            try {
                              await bluetoothPrint(
                                  controller.s,
                                  [
                                    controller.s.restaurant,
                                    'TEST PRINT',
                                    'Cashier: ${controller.s.cashierName}',
                                    'Paper: ${controller.s.paperWidth} mm'
                                  ],
                                  qrData: controller.s.showQrOnReceipt
                                      ? 'MISE-POS-TEST'
                                      : null);
                              controller.message('Test data sent to printer');
                            } catch (e) {
                              controller.message('Test print failed: $e');
                            }
                          },
                          child: const Text('Bluetooth test print'),
                        ),
                        OutlinedButton(
                          onPressed: () async {
                            final temp = {
                              'id': 'SAMPLE-001',
                              'type': 'Dine-in',
                              'table': '5',
                              'status': 'Paid',
                              'created': DateTime.now().toIso8601String(),
                              'paidAt': DateTime.now().toIso8601String(),
                              'discount': 0,
                              'vatBps': controller.s.vatBps,
                              'payment': 'Cash',
                              'received':
                                  Bill(100000, 0, controller.s.vatBps).total,
                              'change': 0,
                              'cashierName': controller.s.cashierName,
                              'lines': [
                                {
                                  'id': 'S1',
                                  'name': 'Sample Meal',
                                  'price': 50000,
                                  'qty': 2
                                },
                              ]
                            };
                            await controller.printSafe(temp, forcePdf: true);
                          },
                          child: const Text('Preview receipt'),
                        )
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text(
                        'QR is supported in PDF and sent as native ESC/POS QR commands over Bluetooth. Printer firmware must support QR model 2. Test before use.',
                        style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
            ),
          ];
          final fields = ListView(
              padding: const EdgeInsets.all(18), children: fieldWidgets);
          final preview = ListView(
            padding: const EdgeInsets.only(right: 18, top: 18, bottom: 18),
            children: [ReceiptPreview(store: controller.s)],
          );
          if (c.maxWidth >= 1000) {
            return Row(children: [
              Expanded(flex: 3, child: fields),
              SizedBox(width: 360, child: preview)
            ]);
          }
          return ListView(padding: const EdgeInsets.all(18), children: [
            ...fieldWidgets,
            const SizedBox(height: 16),
            ReceiptPreview(store: controller.s)
          ]);
        },
      );
}
