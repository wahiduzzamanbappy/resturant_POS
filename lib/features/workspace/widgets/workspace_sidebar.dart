import 'package:flutter/material.dart';
import 'package:supershop_app/core/theme/app_colors.dart';

class WorkspaceSidebar extends StatelessWidget {
  const WorkspaceSidebar(
      {super.key,
      required this.page,
      required this.labels,
      required this.icons,
      required this.restaurant,
      required this.cashierName,
      required this.onSelected});
  final int page;
  final List<String> labels;
  final List<IconData> icons;
  final String restaurant, cashierName;
  final ValueChanged<int> onSelected;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: SingleChildScrollView(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.restaurant, color: Colors.white)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('MISE / POS',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 21)),
                        Text('Restaurant Workspace',
                            style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: 22),
              for (var i = 0; i < labels.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => onSelected(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: page == i
                            ? Colors.white.withOpacity(.14)
                            : Colors.transparent,
                      ),
                      child: Row(
                        children: [
                          Icon(
                              i < icons.length
                                  ? icons[i]
                                  : Icons.circle_outlined,
                              color: Colors.white),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Text(labels[i],
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600))),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.08),
                    borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: [
                    const CircleAvatar(
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.storefront, color: Colors.white)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(restaurant,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700)),
                          Text('Cashier: ${cashierName}',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    )
                  ],
                ),
              )
            ],
          )),
        ),
      ),
    );
  }
}
