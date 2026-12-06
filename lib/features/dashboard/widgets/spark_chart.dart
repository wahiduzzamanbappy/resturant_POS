import 'package:flutter/material.dart';
import 'package:supershop_app/features/dashboard/painters/spark_painter.dart';

class SparkChart extends StatelessWidget {
  const SparkChart({super.key, required this.values});
  final List<double> values;
  @override
  Widget build(BuildContext context) => CustomPaint(
      painter: SparkPainter(values), size: const Size(double.infinity, 90));
}
