import 'package:supershop_app/data/restaurant_store.dart';

const developerFooter = 'Developed by : http://giantssoft.com/';

// Fixed-width thermal receipt: 32 columns (58 mm), 48 (80 mm).
List<String> receiptLines(RestaurantStore s, Map<String, dynamic> o,
    {bool kitchen = false, DateTime? printTime}) {
  final cols = s.paperWidth == 58 ? 32 : 48;
  final result = <String>[];
  final rule = List.filled(cols, '-').join();
  final bill = s.bill(o);
  String amount(int cents) => (cents / 100).toStringAsFixed(2);
  String field(String key) => (o[key] ?? s.branding[key] ?? '').toString();

  List<String> wrap(String value, int width) {
    final lines = <String>[];
    for (final paragraph in value.replaceAll('\r', '').split('\n')) {
      var remaining = paragraph.trim();
      while (remaining.length > width) {
        var cut = remaining.lastIndexOf(' ', width);
        if (cut <= 0) cut = width;
        lines.add(remaining.substring(0, cut));
        remaining = remaining.substring(cut).trimLeft();
      }
      lines.add(remaining);
    }
    return lines;
  }

  void center(String value) {
    for (final line in wrap(value, cols)) {
      result.add(line.padLeft(line.length + (cols - line.length) ~/ 2));
    }
  }

  void left(String value) => result.addAll(wrap(value, cols));
  void pair(String label, String value) {
    if (label.length + value.length + 1 <= cols) {
      result.add(label + value.padLeft(cols - label.length));
    } else {
      left(label);
      if (value.length <= cols) {
        result.add(value.padLeft(cols));
      } else {
        left(value);
      }
    }
  }

  String dateText(Object? value) {
    final d = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (d == null) return '-';
    String two(int n) => n.toString().padLeft(2, '0');
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return '${two(d.month)}/${two(d.day)}/${two(d.year % 100)} '
        '${two(hour)}:${two(d.minute)}:${two(d.second)} '
        '${d.hour < 12 ? 'AM' : 'PM'}';
  }

  center(field('restaurant').toUpperCase());
  if (field('address').isNotEmpty) center(field('address'));
  if (field('phone').isNotEmpty) center('Phone: ${field('phone')}');
  result.add(rule);
  center(kitchen ? 'KITCHEN ORDER TICKET' : 'Guest Bill');
  result.add(rule);
  final table = (o['table'] ?? '').toString();
  if (table.isNotEmpty) left('Table: $table');
  if (kitchen) left('Invoice: ${o['id']}');
  left('Order Type: ${o['type']}');
  left('Order Time: ${dateText(o['transactionTime'] ?? o['created'])}');
  left('Print Time: ${dateText((printTime ?? DateTime.now()).toIso8601String())}');
  if (!kitchen && o['paidAt'] != null) {
    left('Bill Time: ${dateText(o['paidAt'])}');
  }
  final bin = (o['bin'] ?? '').toString().trim();
  if (!kitchen) {
    left('BIN NO: ${bin.isEmpty ? 'Applied' : bin}');
    left('Number of Guest: ${o['guestCount'] ?? 1}');
  }
  if (!kitchen) {
    left(
        'Cashier: ${o['cashierName'] ?? (o['status'] == 'Paid' ? 'Unknown cashier' : s.cashierName)}');
  }
  result.add('');
  center('Order Information');
  result.add(rule);
  if (kitchen) {
    for (final line in s.lines(o)) {
      left('${line['qty']} x ${line['name']}');
    }
  } else {
    final rateWidth = cols == 32 ? 7 : 10;
    final qtyWidth = cols == 32 ? 3 : 5;
    final priceWidth = cols == 32 ? 10 : 13;
    final nameWidth = cols - rateWidth - qtyWidth - priceWidth - 3;
    String row(String name, String rate, String qty, String price) =>
        '${name.padRight(nameWidth)} ${rate.padLeft(rateWidth)} '
        '${qty.padLeft(qtyWidth)} ${price.padLeft(priceWidth)}';
    result.add(
        row(cols == 32 ? 'Item' : 'Item Name', 'Rate', 'Qty', 'Price(Tk.)'));
    result.add(rule);
    for (final line in s.lines(o)) {
      final rate = amount(line['price'] as int);
      final qty = (line['qty'] as int).toString();
      final price = amount((line['price'] as int) * (line['qty'] as int));
      final name = line['name'].toString();
      if (rate.length > rateWidth ||
          qty.length > qtyWidth ||
          price.length > priceWidth) {
        // Preserve large amounts rather than clipping financial figures.
        left(name);
        pair('Rate:', rate);
        pair('Qty:', qty);
        pair('Price(Tk.):', price);
      } else {
        final names = wrap(name, nameWidth);
        result.add(row(names.first, rate, qty, price));
        for (final continuation in names.skip(1)) {
          result.add(continuation);
        }
      }
      result.add(rule);
    }
  }
  if ((o['note'] ?? '').toString().trim().isNotEmpty)
    left('Note: ${o['note']}');
  if (!kitchen) {
    pair('Food Total:', amount(bill.subtotal));
    if (bill.discount != 0) pair('Discount:', amount(bill.discount));
    if (bill.vat != 0) pair('VAT:', amount(bill.vat));
    // The current billing engine has no separate rounding adjustment.
    pair('Rounding:', '0.00');
    result.add(rule);
    pair('Total Amount To Pay:', amount(bill.total));
    result.add(rule);
    if (o['payment'] != null) pair('Payment:', o['payment'].toString());
    if (o['received'] is int) pair('Received:', amount(o['received'] as int));
    if (o['change'] is int) pair('Change:', amount(o['change'] as int));
    result.add(rule);
    center(field('footer').trim().isEmpty
        ? 'Thanks For Your Order.'
        : field('footer'));
    result.add(rule);
    result.add(developerFooter);
  }
  return result;
}
