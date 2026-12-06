import 'package:flutter/material.dart';

class WorkspaceHeader extends StatelessWidget {
  const WorkspaceHeader(
      {super.key,
      required this.title,
      required this.restaurant,
      required this.dateControl});
  final String title, restaurant;
  final Widget dateControl;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 27, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(restaurant, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          dateControl,
        ],
      ),
    );
  }
}
