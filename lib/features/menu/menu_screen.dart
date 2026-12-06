import 'package:flutter/material.dart';
import 'package:supershop_app/features/workspace/workspace_controller.dart';
import 'package:supershop_app/data/restaurant_store.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key, required this.controller});
  final WorkspaceController controller;
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Row(
            children: [
              Expanded(
                  child: Text('Menu library',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800))),
              FilledButton.icon(
                  onPressed: () => controller.editMenu(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add menu item')),
            ],
          ),
          const SizedBox(height: 14),
          ...controller.s.menu.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  title: Text(m['name'] as String,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${m['category']} • ${m['stock']} available'),
                  trailing: Text(money(m['price'] as int),
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  onTap: () => controller.editMenu(m),
                ),
              ),
            ),
          ),
        ],
      );
}
