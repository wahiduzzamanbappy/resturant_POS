import 'package:flutter/material.dart';

class TransactionDateControl extends StatelessWidget {
  const TransactionDateControl(
      {super.key,
      required this.value,
      required this.onPick,
      this.onReset,
      this.compact = false});
  final DateTime value;
  final VoidCallback? onPick, onReset;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final formatted =
        value.toIso8601String().split('.').first.replaceFirst('T', ' ');
    return Wrap(
        spacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          OutlinedButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.calendar_today_outlined, size: 16),
              label: Text(compact ? formatted.substring(0, 10) : formatted,
                  style: const TextStyle(fontSize: 12))),
          if (onReset != null)
            IconButton(
                tooltip: 'Reset to current date and time',
                onPressed: onReset,
                icon: const Icon(Icons.today_outlined)),
        ]);
  }
}
