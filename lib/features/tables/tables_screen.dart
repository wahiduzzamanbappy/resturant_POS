import 'package:flutter/material.dart';
import 'package:supershop_app/features/workspace/workspace_controller.dart';
import 'package:supershop_app/data/restaurant_store.dart';

class TablesScreen extends StatelessWidget {
  const TablesScreen({super.key, required this.controller});
  final WorkspaceController controller;
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text('Table overview',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(12, (i) {
              final table = '${i + 1}';
              Map<String, dynamic>? match;
              for (final open in controller.openOrders) {
                if (open['table'] == table) {
                  match = open;
                  break;
                }
              }
              final matchedOrder = match;
              final available = matchedOrder == null;
              return SizedBox(
                width: 180,
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: CircleAvatar(
                        backgroundColor: available
                            ? Colors.green.shade50
                            : Colors.orange.shade50,
                        child: Icon(Icons.table_restaurant,
                            color: available ? Colors.green : Colors.orange)),
                    title: Text('Table $table'),
                    subtitle: Text(matchedOrder == null
                        ? 'Available'
                        : matchedOrder['status'] as String),
                    onTap: matchedOrder == null
                        ? null
                        : () => controller.selectOrder(matchedOrder),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 18),
          const Text('All open orders',
              style: TextStyle(fontWeight: FontWeight.bold)),
          for (final o in controller.openOrders)
            ListTile(
                title: Text("${o['id']} • ${o['type']}"),
                subtitle: Text(o['status'].toString()),
                trailing: Text(money(controller.s.bill(o).total)),
                onTap: () => controller.selectOrder(o)),
          FilledButton.icon(
              onPressed: controller.createOrder,
              icon: const Icon(Icons.add),
              label: const Text('New order')),
        ],
      );
}
