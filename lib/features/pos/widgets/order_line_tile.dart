import 'package:flutter/material.dart';
import 'package:supershop_app/core/utils/money.dart';

class OrderLineTile extends StatelessWidget {
  const OrderLineTile({super.key, required this.line, this.onRemove});
  final Map<String, dynamic> line;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final qty = line['qty'] as int;
    final price = line['price'] as int;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Expanded(
            flex: 3,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(line['name'].toString(),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('$qty × ${money(price)}',
                  style: Theme.of(context).textTheme.bodySmall),
            ])),
        const SizedBox(width: 6),
        Flexible(
            flex: 2,
            child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(money(qty * price),
                    style: const TextStyle(fontWeight: FontWeight.w700)))),
        if (onRemove != null)
          IconButton(
              tooltip: 'Remove one',
              onPressed: onRemove,
              icon: const Icon(Icons.remove_circle_outline)),
      ]),
    );
  }
}
