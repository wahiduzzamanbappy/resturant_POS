import 'package:flutter/material.dart';
import 'package:supershop_app/features/workspace/workspace_controller.dart';
import 'package:supershop_app/data/restaurant_store.dart';
import 'package:supershop_app/shared/widgets/simple_stat_card.dart';

class SalesScreen extends StatelessWidget {
  const SalesScreen({super.key, required this.controller});
  final WorkspaceController controller;
  @override
  Widget build(BuildContext context) {
    final paid = controller.paidOrders.reversed.toList();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Sales history',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        LayoutBuilder(builder: (context, c) {
          final cards = [
            SimpleStatCard(
                title: 'Selected day gross sales',
                value: money(controller.totalSales(controller.todayOrders))),
            SimpleStatCard(
                title: 'Selected day orders',
                value: '${controller.todayOrders.length}'),
            SimpleStatCard(
                title: 'All-time gross sales',
                value: money(controller.totalSales(controller.paidOrders))),
          ];
          if (c.maxWidth < 650)
            return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final card in cards) ...[card, const SizedBox(height: 8)]
                ]);
          return Row(children: [
            Expanded(child: cards[0]),
            const SizedBox(width: 12),
            Expanded(child: cards[1]),
            const SizedBox(width: 12),
            Expanded(child: cards[2])
          ]);
        }),
        const SizedBox(height: 18),
        Text(
            'Selected day refunds: ${money(controller.analytics.dayRefundTotal)}'),
        Text(
            'Selected day net sales: ${money(controller.totalSales(controller.todayOrders) - controller.analytics.dayRefundTotal)}'),
        Text(
            'All-time net sales: ${money(controller.totalSales(controller.paidOrders) - controller.analytics.refundTotal)}'),
        const SizedBox(height: 12),
        ...paid.map(
          (o) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                title: Text('${o['id']} • ${money(controller.s.bill(o).total)}',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(
                    '${o['status']} • ${o['payment']} • ${o['paidAt']} • Cashier: ${o['cashierName'] ?? 'Unknown cashier'}'),
                trailing: IconButton(
                    icon: const Icon(Icons.print),
                    onPressed: o['status'] == 'Paid'
                        ? () => controller.printSafe(o)
                        : null),
                onTap: () => o['status'] == 'Paid'
                    ? controller.selectOrder(o)
                    : controller.navigate(7),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
