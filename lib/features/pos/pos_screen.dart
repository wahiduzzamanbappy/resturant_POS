import 'package:flutter/material.dart';
import 'package:supershop_app/features/workspace/workspace_controller.dart';
import 'package:supershop_app/features/pos/widgets/menu_grid.dart';
import 'package:supershop_app/features/pos/widgets/order_panel.dart';

class PosScreen extends StatelessWidget {
  const PosScreen({super.key, required this.controller});
  final WorkspaceController controller;
  @override
  Widget build(BuildContext context) {
    final o = controller.order;
    final s = controller.s;
    final category = controller.category;
    final query = controller.query;
    final filtered = s.menu.where((m) {
      final matchesCategory = category == 'All' || m['category'] == category;
      final matchesQuery = query.isEmpty ||
          (m['name'] as String).toLowerCase().contains(query.toLowerCase());
      return matchesCategory && matchesQuery;
    }).toList();
    final categories = [
      'All',
      ...{for (final m in s.menu) m['category'] as String}
    ];

    final menu = PosMenuGrid(
      filtered: filtered,
      categories: categories,
      query: query,
      category: category,
      onQueryChanged: (v) => controller.refresh(() => controller.query = v),
      onCategoryChanged: (v) =>
          controller.refresh(() => controller.category = v),
      onNewOrder: controller.busy ? null : controller.createOrder,
      canTap: (item) =>
          !controller.busy &&
          (item['stock'] as int) > 0 &&
          (o == null ||
              ['Draft', 'Paid', 'Cancelled', 'Refunded'].contains(o['status'])),
      onItemTap: (item) {
        if (o == null ||
            o['status'] == 'Paid' ||
            o['status'] == 'Cancelled' ||
            o['status'] == 'Refunded') {
          controller.createOrder(initialItem: item);
        } else if (o['status'] == 'Draft') {
          controller.change(() => s.addItem(o, item));
        }
      },
    );
    final panel = PosOrderPanel(controller: controller, order: o);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(builder: (context, c) {
        if (c.maxWidth >= 760 && c.maxHeight >= 450) {
          return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: menu),
            const SizedBox(width: 16),
            SizedBox(
                width: (c.maxWidth * .42).clamp(330.0, 430.0).toDouble(),
                child: panel),
          ]);
        }
        return ListView(primary: false, children: [
          SizedBox(height: 490, child: menu),
          const SizedBox(height: 16),
          SizedBox(height: 600, child: panel),
        ]);
      }),
    );
  }
}
