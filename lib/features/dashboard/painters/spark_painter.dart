import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:supershop_app/core/theme/app_colors.dart';

class SparkPainter extends CustomPainter {
  SparkPainter(this.values);
  final List<double> values;
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = AppColors.sparkGrid;
    for (var i = 0; i < 4; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), bg..strokeWidth = 1);
    }
    final p = Path();

    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length <= 1 ? 1 : values.length - 1);
      final y = size.height * (1 - values[i]);
      if (i == 0) {
        p.moveTo(x, y);
      } else {
        p.lineTo(x, y);
      }
    }
    final paint = Paint()
      ..color = AppColors.amber
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawPath(p, paint);
  }

  @override
  bool shouldRepaint(covariant SparkPainter oldDelegate) =>
      !listEquals(oldDelegate.values, values);
}
