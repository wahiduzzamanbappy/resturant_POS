import 'package:flutter/material.dart';
import 'package:supershop_app/data/restaurant_store.dart';
import 'package:supershop_app/features/workspace/workspace_controller.dart';
import 'package:supershop_app/shared/widgets/status_pill.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key, required this.controller});
  final WorkspaceController controller;
  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  String filter = 'All';
  String query = '';
  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final orders = c.s.orders.reversed
        .where((o) =>
            (filter == 'All' ||
                (filter == 'Active'
                    ? RestaurantStore.isOpen(o)
                    : o['status'] == filter)) &&
            '${o['id']} ${o['type']} ${o['table']}'
                .toLowerCase()
                .contains(query.toLowerCase()))
        .toList();
    return ListView(padding: const EdgeInsets.all(18), children: [
      Text('Order History', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 12),
      TextField(
          decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search order ID, type or table'),
          onChanged: (v) => setState(() => query = v)),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final value in [
          'All',
          'Active',
          'Draft',
          'Preparing',
          'Ready',
          'Paid',
          'Cancelled',
          'Refunded'
        ])
          ChoiceChip(
              label: Text(value),
              selected: filter == value,
              onSelected: (_) => setState(() => filter = value)),
      ]),
      const SizedBox(height: 12),
      if (orders.isEmpty) const Center(child: Text('No matching orders')),
      for (final o in orders)
        Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
                child: ExpansionTile(
              title: Text('${o['id']} • ${money(c.s.bill(o).total)}'),
              subtitle:
                  Text('${o['type']} ${o['table'] ?? ''} • ${o['created']}'),
              trailing: StatusPill(status: o['status'].toString()),
              childrenPadding: const EdgeInsets.all(16),
              children: [
                for (final l in c.s.lines(o))
                  ListTile(
                      dense: true,
                      title: Text('${l['qty']} × ${l['name']}'),
                      trailing:
                          Text(money((l['qty'] as int) * (l['price'] as int)))),
                if (o['status'] == 'Cancelled') ...[
                  Text(
                      'Reason: ${o['cancelReason'] ?? 'Not recorded (legacy order)'}'),
                  Text(
                      'Cancelled by: ${o['cancelledBy'] ?? 'Not recorded'} • ${o['cancelledAt'] ?? 'Not recorded'}'),
                  if (o['stockReleased'] != null)
                    Text(o['stockReleased'] == true
                        ? 'Reserved stock released'
                        : 'Stock not automatically returned'),
                  if (o['cancelledFrom'] != null &&
                      o['cancelledFrom'] != 'Draft')
                    Text(o['kitchenCancellationPending'] == true
                        ? 'Kitchen acknowledgement pending'
                        : 'Kitchen acknowledged'),
                ],
                if (o['status'] == 'Refunded') ...[
                  Text(
                      'Refund: ${money(o['refundAmount'] as int)} • ${o['payment']}'),
                  Text('Reason: ${o['refundReason']}'),
                  Text('Refunded by: ${o['refundedBy']} • ${o['refundedAt']}'),
                ],
                Wrap(spacing: 8, runSpacing: 8, children: [
                  if (RestaurantStore.isOpen(o)) ...[
                    FilledButton(
                        onPressed: c.busy ? null : () => c.selectOrder(o),
                        child: const Text('Open order')),
                    OutlinedButton(
                        onPressed: c.busy ? null : () => c.cancelOrder(o),
                        child: const Text('Cancel order')),
                  ],
                  if (o['status'] == 'Paid') ...[
                    OutlinedButton(
                        onPressed: c.busy ? null : () => c.printSafe(o),
                        child: const Text('Reprint receipt')),
                    OutlinedButton(
                        onPressed: c.busy ? null : () => c.refundOrder(o),
                        child: const Text('Record refund')),
                  ],
                ]),
              ],
            ))),
    ]);
  }
}
