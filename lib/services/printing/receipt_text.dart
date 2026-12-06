import 'package:supershop_app/data/restaurant_store.dart';

List<String> receiptLines(RestaurantStore s, Map<String, dynamic> o,
    {bool kitchen = false}) {
  final b = s.bill(o);
  final tableText =
      (o['table'] ?? '').toString().isEmpty ? '' : ' | Table ${o['table']}';
  return [
    for (final k in ['restaurant', 'address', 'phone'])
      if ((o[k] ?? s.branding[k] ?? '').toString().isNotEmpty)
        (o[k] ?? s.branding[k]).toString(),
    kitchen ? 'KITCHEN ORDER TICKET' : 'SALES RECEIPT',
    '${o['id']} | ${o['type']}$tableText',
    (o['paidAt'] ?? o['created'])
        .toString()
        .replaceFirst('T', ' ')
        .split('.')
        .first,
    if (!kitchen &&
        (o['cashierName'] ??
                (o['status'] == 'Paid' ? 'Unknown cashier' : s.cashierName))
            .toString()
            .isNotEmpty)
      'Cashier: ${(o['cashierName'] ?? (o['status'] == 'Paid' ? 'Unknown cashier' : s.cashierName))}',
    '--------------------------------',
    for (final l in s.lines(o)) ...[
      '${l['qty']} x ${l['name']}',
      if (!kitchen)
        '${money(l['price'] as int)} each | ${money((l['qty'] as int) * (l['price'] as int))}'
    ],
    if ((o['note'] ?? '').toString().isNotEmpty) 'Note: ${o['note']}',
    if (!kitchen) ...[
      '--------------------------------',
      'Subtotal: ${money(b.subtotal)}',
      'Discount: ${money(b.discount)}',
      'VAT: ${money(b.vat)}',
      'TOTAL: ${money(b.total)}',
      'Payment: ${o['payment']}',
      'Received: ${money(o['received'] as int)}',
      'Change: ${money(o['change'] as int)}',
      (o['footer'] ?? s.footer).toString(),
    ]
  ];
}
