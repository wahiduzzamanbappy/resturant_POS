import 'package:flutter/material.dart';
import 'package:supershop_app/core/theme/app_colors.dart';

class PersonRow extends StatelessWidget {
  const PersonRow(
      {super.key, required this.name, required this.role, required this.value});
  final String name;
  final String role;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(children: [
          const CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.avatarBackground,
              child: Icon(Icons.person, color: AppColors.primary)),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(role,
                    style: const TextStyle(fontSize: 12, color: Colors.grey))
              ])),
          Flexible(
              child: Text(value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontWeight: FontWeight.w800)))
        ]),
      );
}
