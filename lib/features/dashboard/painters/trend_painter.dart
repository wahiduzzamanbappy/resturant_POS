import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:supershop_app/core/theme/app_colors.dart';

class TrendPainter extends CustomPainter {
  TrendPainter(this.series);
  final List<List<double>> series;
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.chartGrid
      ..strokeWidth = 1;
    for (var i = 0; i < 5; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    const colors = [AppColors.amber, AppColors.trendOrders, AppColors.delivery];
    for (var i = 0; i < series.length; i++) {
      _line(canvas, size, series[i], colors[i % colors.length]);
    }
  }

  void _line(Canvas canvas, Size size, List<double> values, Color color) {
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length <= 1 ? 1 : values.length - 1);
      final y = size.height * (1 - values[i]);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      canvas.drawCircle(Offset(x, y), 3.2, Paint()..color = color);
    }
    canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(covariant TrendPainter oldDelegate) =>
      oldDelegate.series.length != series.length ||
      List.generate(series.length,
              (i) => !listEquals(oldDelegate.series[i], series[i]))
          .any((changed) => changed);
}
