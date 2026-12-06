import 'package:flutter/material.dart';
import 'package:supershop_app/features/workspace/workspace_controller.dart';
import 'package:supershop_app/shared/widgets/status_pill.dart';

class KitchenScreen extends StatelessWidget {
  const KitchenScreen({super.key, required this.controller});
  final WorkspaceController controller;
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text('Kitchen tickets',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          for (final o in controller.s.orders
              .where((o) => o['kitchenCancellationPending'] == true))
            Card(
                child: ListTile(
              leading:
                  const Icon(Icons.warning_amber_rounded, color: Colors.red),
              title: Text('CANCELLED: ${o['id']}'),
              subtitle:
                  Text('Stop preparation / service. ${o['cancelReason']}'),
              trailing: TextButton(
                  onPressed: controller.busy
                      ? null
                      : () => controller.change(
                          () => controller.s.acknowledgeCancellation(o)),
                  child: const Text('Acknowledge')),
            )),
          ...controller.s.orders
              .where(
                  (o) => o['status'] == 'Preparing' || o['status'] == 'Ready')
              .map(
                (o) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                  child: Text(
                                      '${o['id']} • ${o['type']} ${o['table'] ?? ''}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 18))),
                              StatusPill(status: o['status'] as String),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ...controller.s.lines(o).map((l) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text('${l['qty']} × ${l['name']}'),
                              )),
                          if ((o['note'] ?? '').toString().isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text('Note: ${o['note']}'),
                          ],
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              if (o['status'] == 'Preparing')
                                FilledButton.tonal(
                                    onPressed: controller.busy
                                        ? null
                                        : () => controller.change(
                                            () => controller.s.ready(o)),
                                    child: const Text('Mark ready')),
                              OutlinedButton(
                                  onPressed: () =>
                                      controller.printSafe(o, kitchen: true),
                                  child: const Text('Print KOT')),
                              TextButton(
                                  onPressed: () => controller.selectOrder(o),
                                  child: const Text('Open order')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
        ],
      );
}
