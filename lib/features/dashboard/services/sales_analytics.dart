import 'dart:math' as math;
import 'package:supershop_app/data/restaurant_store.dart';

class SalesAnalytics {
  const SalesAnalytics(this.s, this.date);
  final RestaurantStore s;
  final DateTime date;
  List<Map<String, dynamic>> get paidOrders => s.orders
      .where((o) => ['Paid', 'Refunded'].contains(o['status']))
      .toList();
  List<Map<String, dynamic>> get openOrders =>
      s.orders.where(RestaurantStore.isOpen).toList();
  Iterable<Map<String, dynamic>> get todayOrders {
    final now = date;
    return paidOrders.where((o) {
      final d =
          DateTime.tryParse((o['paidAt'] ?? o['created'] ?? '').toString())
              ?.toLocal();
      if (d == null) return false;
      return d.year == now.year && d.month == now.month && d.day == now.day;
    });
  }

  int get refundTotal => s.orders
      .where((o) => o['status'] == 'Refunded')
      .fold<int>(0, (sum, o) => sum + (o['refundAmount'] as int? ?? 0));
  int get dayRefundTotal => s.orders.where((o) {
        final d =
            DateTime.tryParse((o['refundedAt'] ?? '').toString())?.toLocal();
        return o['status'] == 'Refunded' &&
            d != null &&
            d.year == date.year &&
            d.month == date.month &&
            d.day == date.day;
      }).fold<int>(0, (sum, o) => sum + (o['refundAmount'] as int? ?? 0));

  int totalSales(Iterable<Map<String, dynamic>> orders) =>
      orders.fold<int>(0, (a, o) => a + s.bill(o).total);

  Map<String, int> categoryRevenue() {
    final out = <String, int>{};
    for (final o in todayOrders) {
      for (final line in s.lines(o)) {
        Map<String, dynamic>? item;
        for (final m in s.menu) {
          if (m['id'] == line['id']) {
            item = m;
            break;
          }
        }
        final cat =
            (line['category'] ?? item?['category'] ?? 'Custom') as String;
        out[cat] =
            (out[cat] ?? 0) + (line['price'] as int) * (line['qty'] as int);
      }
    }
    return out;
  }

  Map<String, int> paymentMix() {
    final map = {'Dine-in': 0, 'Takeaway': 0, 'Delivery': 0};
    for (final o in todayOrders) {
      map[o['type'] as String] =
          (map[o['type'] as String] ?? 0) + s.bill(o).total;
    }
    return map;
  }

  List<MapEntry<String, int>> trendingItems() {
    final counter = <String, int>{};
    for (final o in todayOrders) {
      for (final line in s.lines(o)) {
        counter[line['name'] as String] =
            (counter[line['name'] as String] ?? 0) + (line['qty'] as int);
      }
    }
    final result = counter.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return result.take(5).toList();
  }

  Map<String, int> cashierSales() {
    final result = <String, int>{};
    for (final o in todayOrders) {
      final name = (o['cashierName'] ?? 'Unknown cashier').toString();
      result[name] = (result[name] ?? 0) + s.bill(o).total;
    }
    return result;
  }

  List<double> hourlySeries(String metric) {
    final buckets = List<double>.filled(24, 0);
    for (final o in todayOrders) {
      final hour = DateTime.parse((o['paidAt'] ?? o['created']) as String)
          .toLocal()
          .hour;
      final b = s.bill(o);
      buckets[hour] += (metric == 'orders'
              ? 1
              : metric == 'discount'
                  ? b.discount
                  : b.total)
          .toDouble();
    }
    final maxValue = buckets.reduce(math.max);
    return maxValue <= 0 ? buckets : buckets.map((v) => v / maxValue).toList();
  }
}
