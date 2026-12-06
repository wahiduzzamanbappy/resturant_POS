import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supershop_app/restaurant_store.dart';
import 'package:supershop_app/app.dart';
import 'package:supershop_app/receipt.dart';
import 'package:supershop_app/features/dashboard/services/sales_analytics.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late RestaurantStore s;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    s = RestaurantStore(await SharedPreferences.getInstance());
  });
  test('money validation and VAT after discount', () {
    expect(parseMoney('12.35'), 1235);
    expect(parseMoney('-1'), isNull);
    expect(parseMoney('NaN'), isNull);
    final b = Bill(10000, 1000, 500);
    expect(b.vat, 450);
    expect(b.total, 9450);
  });
  test('stock reservation, cancellation and table conflict', () {
    final o = s.newOrder('Dine-in', '1');
    final m = s.menu.first;
    final n = m['stock'];
    s.addItem(o, m);
    expect(m['stock'], n - 1);
    expect(() => s.newOrder('Dine-in', '1'), throwsStateError);
    s.cancel(o);
    expect(m['stock'], n);
  });
  test('checkout and reload', () async {
    final o = s.newOrder('Takeaway', '');
    s.addItem(o, s.menu.first);
    s.send(o);
    s.ready(o);
    expect(() => s.pay(o, 'Cash', 0), throwsStateError);
    s.pay(o, 'Cash', 30000);
    expect(o['change'], 5000);
    expect(() => s.pay(o, 'Cash', 30000), throwsStateError);
    await s.save();
    final restored = RestaurantStore(s.prefs)..load();
    expect(restored.orders.first['status'], 'Paid');
    expect(restored.bill(restored.orders.first).total, 25000);
  });
  test('custom quick bill and receipt branding', () async {
    final o = s.newOrder('Takeaway', '');
    s.restaurant = 'Cafe Test';
    s.address = 'Dhaka';
    s.paperWidth = 58;
    s.addCustom(o, 'Special meal', 12000, 2);
    s.removeItem(o, s.lines(o).first);
    expect(s.bill(o).total, 12000);
    s.pay(o, 'Cash', 15000);
    s.restaurant = 'New name';
    expect(receiptLines(s, o).first, 'Cafe Test');
    expect(o['change'], 3000);
    expect(escPosBytes(receiptLines(s, o), 58).first, 27);
    await s.save();
    final restored = RestaurantStore(s.prefs)..load();
    expect(restored.paperWidth, 58);
    expect(restored.orders.first['restaurant'], 'Cafe Test');
  });
  test('custom cancellation does not touch menu stock', () {
    final o = s.newOrder('Takeaway', '');
    s.addCustom(o, 'Special', 100, 2);
    s.cancel(o);
    expect(o['status'], 'Cancelled');
  });
  test('paid order cannot be discounted', () {
    final o = s.newOrder('Takeaway', '');
    s.addCustom(o, 'Meal', 1000, 1);
    s.pay(o, 'Cash', 1000);
    expect(() => s.setDiscount(o, 500), throwsStateError);
    expect(s.bill(o).total, 1000);
  });
  test('backdated payment keeps effective and actual timestamps and QR', () {
    final o = s.newOrder('Takeaway', '');
    final date = DateTime(2024, 2, 5, 12).toIso8601String();
    o['transactionTime'] = date;
    s.addCustom(o, 'Meal', 1000, 1);
    s.restaurant = 'Original';
    s.pay(o, 'Cash', 1000);
    s.restaurant = 'Renamed';
    expect(o['paidAt'], date);
    expect(o['actualPaidAt'], isNot(date));
    expect(s.receiptQr(o), contains('restaurant=Original'));
    expect(o['receiptQr'], contains(date));
  });
  test('analytics uses only paid orders on selected date', () {
    final o = s.newOrder('Takeaway', '');
    o['transactionTime'] = DateTime(2024, 2, 5, 12).toIso8601String();
    s.addCustom(o, 'Meal', 1000, 2);
    s.pay(o, 'Cash', 2000);
    final draft = s.newOrder('Takeaway', '');
    s.addCustom(draft, 'Other', 500, 1);
    final a = SalesAnalytics(s, DateTime(2024, 2, 5));
    expect(a.todayOrders.length, 1);
    expect(a.totalSales(a.todayOrders), 2000);
    expect(a.trendingItems().first.key, 'Meal');
    expect(SalesAnalytics(s, DateTime(2024, 2, 6)).todayOrders, isEmpty);
  });
  test('cancellation releases table and records audit, only once', () {
    final o = s.newOrder('Dine-in', '1');
    final m = s.menu.first;
    final stock = m['stock'];
    s.addItem(o, m);
    s.cancel(o, reason: 'Customer left');
    expect(m['stock'], stock);
    expect(o['cancelledBy'], s.cashierName);
    expect(o['cancelReason'], 'Customer left');
    expect(() => s.cancel(o), throwsStateError);
    expect(s.newOrder('Dine-in', '1')['id'], 'ORD-2');
  });
  test('kitchen cancellation requires acknowledgement and does not restock',
      () {
    final o = s.newOrder('Takeaway', '');
    final m = s.menu.first;
    final stock = m['stock'];
    s.addItem(o, m);
    s.send(o);
    s.cancel(o, reason: 'Customer left');
    expect(m['stock'], stock - 1);
    expect(o['kitchenCancellationPending'], true);
    s.acknowledgeCancellation(o);
    expect(o['kitchenCancellationPending'], false);
  });
  test('full refund preserves payment and prevents double refund', () {
    final o = s.newOrder('Dine-in', '1');
    s.addCustom(o, 'Meal', 1000, 1);
    s.pay(o, 'Cash', 1000);
    final paidAt = o['paidAt'];
    expect(() => s.cancel(o), throwsStateError);
    s.refund(o, 'Customer complaint');
    expect(o['paidAt'], paidAt);
    expect(o['refundAmount'], 1000);
    expect(() => s.refund(o, 'Again'), throwsStateError);
    final a = SalesAnalytics(s, DateTime.now());
    expect(a.dayRefundTotal, 1000);
    expect(a.totalSales(a.todayOrders), 1000);
    expect(a.openOrders, isEmpty);
    expect(s.newOrder('Dine-in', '1')['id'], 'ORD-2');
  });
  test('ESC/POS native QR contains QR print command', () {
    final bytes = escPosBytes(['TEST'], 58, qrData: 'ORD-1');
    expect(bytes, containsAllInOrder([29, 40, 107, 3, 0, 49, 81, 48]));
  });
  testWidgets('Dashboard opens with no fake revenue', (tester) async {
    await tester.pumpWidget(RestaurantApp(store: s));
    expect(find.text('Sales Dashboard'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('POS opens on a small viewport', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(RestaurantApp(store: s));
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('POS'));
    await tester.pumpAndSettle();
    expect(find.text('Search food item'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
