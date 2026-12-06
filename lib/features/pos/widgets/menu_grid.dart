import 'package:flutter/material.dart';
import 'package:supershop_app/features/pos/widgets/food_menu_card.dart';

class PosMenuGrid extends StatelessWidget {
  const PosMenuGrid(
      {super.key,
      required this.filtered,
      required this.categories,
      required this.query,
      required this.category,
      required this.onQueryChanged,
      required this.onCategoryChanged,
      required this.onNewOrder,
      required this.onItemTap,
      required this.canTap});
  final List<Map<String, dynamic>> filtered;
  final List<String> categories;
  final String query, category;
  final ValueChanged<String> onQueryChanged, onCategoryChanged;
  final VoidCallback? onNewOrder;
  final ValueChanged<Map<String, dynamic>> onItemTap;
  final bool Function(Map<String, dynamic>) canTap;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: query,
                  decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search food item'),
                  onChanged: onQueryChanged,
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                  onPressed: onNewOrder,
                  icon: const Icon(Icons.add),
                  label: const Text('New order')),
            ],
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories
                  .map((c) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(c),
                          selected: category == c,
                          onSelected: (_) => onCategoryChanged(c),
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              primary: false,
              itemCount: filtered.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 260,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 235,
              ),
              itemBuilder: (context, i) {
                final m = filtered[i];
                return FoodMenuCard(
                    m: m, onTap: canTap(m) ? () => onItemTap(m) : null);
              },
            ),
          )
        ],
      );
}
