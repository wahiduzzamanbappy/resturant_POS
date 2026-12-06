import 'package:flutter/material.dart';
import 'package:supershop_app/core/theme/app_colors.dart';

class DishRow extends StatelessWidget {
  const DishRow(
      {super.key, required this.name, required this.count, required this.tag});
  final String name;
  final String count;
  final String tag;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(children: [
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                  color: AppColors.tagBackground,
                  borderRadius: BorderRadius.circular(10)),
              child: Text(tag,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary))),
          const SizedBox(width: 10),
          Expanded(
              child: Text(name,
                  style: const TextStyle(fontWeight: FontWeight.w700))),
          Text(count, style: const TextStyle(fontWeight: FontWeight.w900))
        ]),
      );
}
