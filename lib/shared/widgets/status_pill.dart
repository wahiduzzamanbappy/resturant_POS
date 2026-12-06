import 'package:flutter/material.dart';

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (status) {
      case 'Cancelled':
      case 'Refunded':
        bg = Colors.red.shade50;
        fg = Colors.red.shade800;
        break;
      case 'Paid':
        bg = Colors.green.shade50;
        fg = Colors.green.shade800;
        break;
      case 'Preparing':
        bg = Colors.orange.shade50;
        fg = Colors.orange.shade800;
        break;
      case 'Ready':
        bg = Colors.blue.shade50;
        fg = Colors.blue.shade800;
        break;
      default:
        bg = Colors.grey.shade100;
        fg = Colors.black87;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(status,
          style: TextStyle(color: fg, fontWeight: FontWeight.w700)),
    );
  }
}
