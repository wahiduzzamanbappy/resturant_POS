import 'package:flutter/material.dart';
import 'package:supershop_app/features/workspace/workspace_controller.dart';
import 'package:supershop_app/data/restaurant_store.dart';
import 'package:supershop_app/core/theme/app_colors.dart';
import 'package:supershop_app/shared/widgets/summary_line.dart';
import 'package:supershop_app/shared/widgets/status_pill.dart';
import 'package:supershop_app/features/pos/widgets/quick_item_entry.dart';
import 'package:supershop_app/features/pos/widgets/order_line_tile.dart';

class PosOrderPanel extends StatelessWidget {
  const PosOrderPanel(
      {super.key, required this.controller, required this.order});

  final WorkspaceController controller;
  final Map<String, dynamic>? order;

  @override
  Widget build(BuildContext context) {
    final o = order;
    if (o == null || ['Cancelled', 'Refunded'].contains(o['status'])) {
      return Card(
          child: Center(
              child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.point_of_sale_rounded, size: 48),
          const SizedBox(height: 12),
          const Text('No active order selected', textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton.icon(
              onPressed: controller.busy ? null : controller.createOrder,
              icon: const Icon(Icons.add),
              label: const Text('Create order')),
        ]),
      )));
    }
    final table = (o['table'] ?? '').toString();
    final orderType = o['type'].toString();
    final orderLabel = table.isEmpty ? orderType : '$orderType • Table $table';
    final bill = controller.s.bill(o);
    final lines = controller.s.lines(o);
    return Card(
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(orderLabel,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text(o['id'] as String,
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
                StatusPill(status: o['status'] as String),
              ],
            ),
            const SizedBox(height: 14),
            if (o['status'] == 'Draft')
              QuickItemEntry(
                key: ValueKey('quick-${o['id']}'),
                busy: controller.busy,
                onAdd: (name, price, qty) =>
                    controller.addInlineItem(o, name, price, qty),
              ),
            if (o['status'] == 'Draft')
              TextButton.icon(
                onPressed: controller.busy
                    ? null
                    : () async {
                        final v = await controller.prompt(
                            'Order note', (o['note'] ?? '').toString());
                        if (v != null && controller.mounted)
                          await controller.change(() => o['note'] = v);
                      },
                icon: const Icon(Icons.sticky_note_2_outlined),
                label: const Text('Order note'),
              ),
            const SizedBox(height: 12),
            SizedBox(
              height: lines.isEmpty ? 80 : 220,
              child: lines.isEmpty
                  ? const Center(child: Text('Add menu items to this order.'))
                  : ListView.separated(
                      primary: false,
                      itemBuilder: (context, i) {
                        final line = lines[i];
                        return OrderLineTile(
                          line: line,
                          onRemove: o['status'] == 'Draft' && !controller.busy
                              ? () => controller.change(
                                  () => controller.s.removeItem(o, line))
                              : null,
                        );
                      },
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemCount: lines.length,
                    ),
            ),
            const SizedBox(height: 12),
            SummaryLine('Subtotal', money(bill.subtotal)),
            const SizedBox(height: 8),
            Row(children: [
              const Expanded(child: Text('Discount')),
              Flexible(
                  child:
                      Text(money(bill.discount), textAlign: TextAlign.right)),
              if (o['status'] == 'Draft')
                IconButton(
                    tooltip: 'Edit discount',
                    onPressed: controller.busy
                        ? null
                        : () => controller.applyDiscount(o),
                    icon: const Icon(Icons.edit_outlined)),
            ]),
            const SizedBox(height: 8),
            SummaryLine(
                'VAT (${(o['vatBps'] as int? ?? controller.s.vatBps) / 100}%)',
                money(bill.vat)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: AppColors.primary,
              ),
              child: Row(
                children: [
                  const Expanded(
                      child: Text('Total Payable',
                          style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w700))),
                  Flexible(
                      child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(money(bill.total),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900)))),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (RestaurantStore.isOpen(o))
                  OutlinedButton(
                      onPressed: controller.busy
                          ? null
                          : () => controller.cancelOrder(o),
                      child: const Text('Cancel order')),
                if (o['status'] == 'Draft')
                  FilledButton.tonal(
                      onPressed: controller.busy || lines.isEmpty
                          ? null
                          : () => controller.change(() => controller.s.send(o)),
                      child: const Text('Send to kitchen')),
                if (o['status'] == 'Preparing')
                  FilledButton.tonal(
                      onPressed: controller.busy
                          ? null
                          : () =>
                              controller.change(() => controller.s.ready(o)),
                      child: const Text('Mark ready')),
                if (o['status'] != 'Cancelled' && lines.isNotEmpty)
                  OutlinedButton(
                      onPressed: controller.busy
                          ? null
                          : () => controller.printSafe(o,
                              kitchen: o['status'] != 'Paid'),
                      child: Text(
                          o['status'] == 'Paid' ? 'Reprint' : 'Print KOT')),
                if (o['status'] != 'Cancelled' &&
                    lines.isNotEmpty &&
                    controller.s.printMode == 'Bluetooth')
                  OutlinedButton(
                      onPressed: controller.busy
                          ? null
                          : () => controller.printSafe(
                                o,
                                kitchen: o['status'] != 'Paid',
                                forcePdf: true,
                              ),
                      child: const Text('Print PDF')),
                if (o['status'] == 'Paid')
                  OutlinedButton(
                      onPressed: controller.busy
                          ? null
                          : () => controller.refundOrder(o),
                      child: const Text('Record refund')),
                if (o['status'] == 'Draft' || o['status'] == 'Ready')
                  FilledButton(
                      onPressed: controller.busy || lines.isEmpty
                          ? null
                          : () => controller.pay(o),
                      child: const Text('Collect payment')),
              ],
            )
          ],
        ),
      ),
    );
  }
}
