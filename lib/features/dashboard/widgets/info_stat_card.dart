import 'package:flutter/material.dart';
import 'package:supershop_app/features/dashboard/widgets/spark_chart.dart';

class InfoStatCard extends StatelessWidget {
  const InfoStatCard(
      {super.key,
      required this.title,
      required this.value,
      required this.subtitle,
      required this.icon,
      required this.accent,
      required this.trend});
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final List<double> trend;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, color: accent),
              const SizedBox(width: 8),
              Flexible(
                  child: Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w700)))
            ]),
            const SizedBox(height: 14),
            Text(value,
                style:
                    const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text(subtitle, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 18),
            SizedBox(height: 90, child: SparkChart(values: trend)),
          ],
        ),
      ),
    );
  }
}
