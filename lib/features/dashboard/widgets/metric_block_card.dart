import 'package:flutter/material.dart';
import 'package:supershop_app/core/theme/app_colors.dart';
import 'package:supershop_app/features/dashboard/widgets/metric_data.dart';

class MetricBlockCard extends StatelessWidget {
  const MetricBlockCard({super.key, required this.metrics});
  final List<MetricData> metrics;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: metrics
              .map(
                (m) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.metricBorder)),
                    child: Row(children: [
                      CircleAvatar(radius: 8, backgroundColor: m.color),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(m.label,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600))),
                      Flexible(
                          child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(m.value,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 20))))
                    ]),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
