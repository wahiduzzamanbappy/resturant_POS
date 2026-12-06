import 'package:flutter/material.dart';
import 'package:supershop_app/core/theme/app_colors.dart';
import 'package:supershop_app/shared/widgets/legend_dot.dart';
import 'package:supershop_app/features/dashboard/painters/ring_painter.dart';

class RingRevenueCard extends StatelessWidget {
  const RingRevenueCard(
      {super.key,
      required this.title,
      required this.valueLabel,
      required this.series});
  final String title;
  final String valueLabel;
  final Map<String, int> series;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.pie_chart_rounded, color: AppColors.amber),
              const SizedBox(width: 8),
              Flexible(
                  child: Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w700)))
            ]),
            const SizedBox(height: 12),
            Center(
              child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: 180,
                    height: 180,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size.square(180),
                          painter: RingPainter(
                            values: series.values.toList(),
                          ),
                        ),
                        SizedBox(
                          width: 116,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Gross Revenue',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 5),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  valueLabel.replaceFirst('BDT ', ''),
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'BDT',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: [
                const LegendDot(color: AppColors.primary, label: 'Dine-in'),
                const LegendDot(color: AppColors.amber, label: 'Takeaway'),
                const LegendDot(color: AppColors.delivery, label: 'Delivery'),
              ],
            )
          ],
        ),
      ),
    );
  }
}
