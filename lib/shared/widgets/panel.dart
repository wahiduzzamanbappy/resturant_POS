import 'package:flutter/material.dart';

class Panel extends StatelessWidget {
  const Panel(
      {super.key, required this.title, this.trailing, required this.child});
  final String title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 18))),
            if (trailing != null) trailing!
          ]),
          const SizedBox(height: 8),
          child
        ]),
      ),
    );
  }
}
