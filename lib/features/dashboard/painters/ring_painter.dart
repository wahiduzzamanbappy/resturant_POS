import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:supershop_app/core/theme/app_colors.dart';
import 'dart:math' as math;

class RingPainter extends CustomPainter {
  RingPainter({required this.values});
  final List<int> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.shortestSide <= 18) return;
    const colors = [AppColors.primary, AppColors.amber, AppColors.delivery];
    final rect = Rect.fromCircle(
        center: Offset(size.width / 2, size.height / 2),
        radius: math.max(0.0, math.min(size.width, size.height) / 2 - 9));
    final total = values.where((v) => v > 0).fold<int>(0, (a, b) => a + b);
    var start = -math.pi / 2;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..color = AppColors.ringTrack;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);
    if (total <= 0) return;
    for (var i = 0; i < values.length; i++) {
      if (values[i] <= 0) continue;
      final double sweep = (values[i] / total) * math.pi * 2;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..strokeCap = StrokeCap.round
        ..color = colors[i % colors.length];
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant RingPainter oldDelegate) =>
      !listEquals(oldDelegate.values, values);
}
