import 'package:flutter/material.dart';
import 'package:supershop_app/data/restaurant_store.dart';
import 'package:supershop_app/core/theme/app_colors.dart';

class FoodMenuCard extends StatelessWidget {
  const FoodMenuCard({super.key, required this.m, required this.onTap});
  final Map<String, dynamic> m;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                        colors: [Colors.amber.shade100, Colors.white]),
                  ),
                  child: const Center(
                    child: Icon(Icons.restaurant,
                        size: 54, color: AppColors.foodIcon),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(m['name'] as String,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('${m['category']} • ${m['stock']} left',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                      child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(money(m['price'] as int),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary)))),
                  CircleAvatar(
                    radius: 18,
                    backgroundColor:
                        onTap == null ? Colors.grey : AppColors.primary,
                    child: Icon(onTap == null ? Icons.block : Icons.add,
                        color: Colors.white),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
