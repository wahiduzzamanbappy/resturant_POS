import 'package:flutter/material.dart';
import 'package:supershop_app/features/dashboard/painters/trend_painter.dart';

class TrendChart extends StatelessWidget {
  const TrendChart({super.key, required this.series});
  final List<List<double>> series;
  @override
  Widget build(BuildContext context) => CustomPaint(
      painter: TrendPainter(series), size: const Size(double.infinity, 170));
}
