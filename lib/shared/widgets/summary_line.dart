import 'package:flutter/material.dart';

class SummaryLine extends StatelessWidget {
  const SummaryLine(this.left, this.right, {super.key, this.strong = false});
  final String left;
  final String right;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
        fontWeight: strong ? FontWeight.w900 : FontWeight.w600,
        fontSize: strong ? 18 : 14);
    return Row(children: [
      Expanded(child: Text(left, style: style)),
      Flexible(child: Text(right, style: style, textAlign: TextAlign.right))
    ]);
  }
}
