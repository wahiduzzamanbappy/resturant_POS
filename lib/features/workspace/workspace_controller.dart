import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:supershop_app/data/restaurant_store.dart';
import 'package:supershop_app/services/printing/receipt_service.dart';
import 'package:supershop_app/services/printing/bluetooth_printer.dart';
import 'package:supershop_app/features/dashboard/services/sales_analytics.dart';

abstract class WorkspaceHost extends StatefulWidget {
  const WorkspaceHost({super.key, required this.store});

  final RestaurantStore store;
}

abstract class WorkspaceController extends State<WorkspaceHost> {
  RestaurantStore get s => widget.store;

  void refresh(VoidCallback action) {
    if (mounted) setState(action);
  }

  int page = 0;

  void navigate(int index) {
    if (busy) return;

    refresh(() {
      page = index;

      if (index == 1 && order != null) {
        selectedTransactionTime =
            !RestaurantStore.isOpen(order!) ? null : orderOverride(order);
      }
    });
  }

  String? active;
  String query = '';
  String category = 'All';
  bool busy = false;

  DateTime? selectedTransactionTime;
  DateTime? reportTime;

  DateTime get transactionTime =>
      (page == 1 ? selectedTransactionTime : reportTime) ?? DateTime.now();

  DateTime? orderOverride(Map<String, dynamic>? o) =>
      DateTime.tryParse((o?['transactionTime'] ?? '').toString())?.toLocal();

  Future<void> setTransactionTime(DateTime? value) async {
    if (busy || !mounted) return;

    final current = order;

    if (value != null && value.isAfter(DateTime.now())) {
      message('Future transaction times are not allowed.');
      return;
    }

    if (page == 1 && current != null && !RestaurantStore.isOpen(current)) {
      return;
    }

    if (page == 1 &&
        current != null &&
        (current['status'] == 'Draft' ||
            current['status'] == 'Ready' ||
            current['status'] == 'Preparing')) {
      final saved = await change(() {
        current['actualCreatedAt'] ??= current['created'];

        if (value == null) {
          current.remove('transactionTime');
          current['created'] = current['actualCreatedAt'];
        } else {
          current['transactionTime'] = value.toIso8601String();
          current['created'] = value.toIso8601String();
        }
      });

      if (!saved || !mounted) return;
    }

    refresh(() {
      if (page == 1) {
        selectedTransactionTime = value;
      } else {
        reportTime = value;
      }
    });
  }

  Future<void> pickTransactionTime() async {
    if (busy || !mounted) return;

    final now = DateTime.now();

    final initial =
        (page == 1 ? orderOverride(order) : null) ?? transactionTime;

    final date = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(math.min(2000, initial.year)),
      lastDate: now,
      helpText: 'Select transaction date',
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
      helpText: 'Select transaction time',
    );

    if (time == null || !mounted) return;

    final value = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    if (value.isAfter(DateTime.now())) {
      message('Future transaction times are not allowed.');
      return;
    }

    await setTransactionTime(value);
  }

  Map<String, dynamic>? get order {
    for (final o in s.orders) {
      if (o['id'] == active) return o;
    }

    return null;
  }

  void message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<bool> change(VoidCallback action) async {
    if (busy || !mounted) return false;

    final before = jsonEncode(s.toJson());
    final previousActive = active;
    final previousTransactionTime = selectedTransactionTime;

    refresh(() => busy = true);

    try {
      action();
      await s.save();
      return true;
    } catch (e) {
      s.restore(before);
      active = previousActive;
      selectedTransactionTime = previousTransactionTime;

      message(e.toString());
      return false;
    } finally {
      if (mounted) {
        refresh(() => busy = false);
      }
    }
  }

  // FIXED: Use the inherited State.context.
  // No separate BuildContext parameter is required.
  Future<void> printSafe(
    Map<String, dynamic> o, {
    bool kitchen = false,
    bool forcePdf = false,
  }) async {
    if (!mounted) return;

    try {
      await printOrder(
        s,
        o,
        context: context,
        kitchen: kitchen,
        forcePdf: forcePdf,
      );
    } catch (e) {
      if (mounted) {
        message(
          'Printing failed. Retry from the order or sales history. $e',
        );
      }
    }
  }

  Future<void> createOrder({
    Map<String, dynamic>? initialItem,
  }) async {
    if (busy || !mounted) return;

    String type = 'Dine-in';
    String table = '1';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('New order'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: type,
                items: ['Dine-in', 'Takeaway', 'Delivery']
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setLocal(() => type = v!),
              ),
              if (type == 'Dine-in') ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: table,
                  decoration: const InputDecoration(
                    labelText: 'Table number',
                  ),
                  items: List.generate(12, (i) => '${i + 1}')
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text('Table $e'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setLocal(() => table = v!),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );

    if (ok == true && mounted) {
      final saved = await change(() {
        final newOrder = s.newOrder(
          type,
          type == 'Dine-in' ? table : '',
        );

        final chosen = page == 1
            ? (order != null &&
                    ['Paid', 'Cancelled', 'Refunded'].contains(order!['status'])
                ? null
                : selectedTransactionTime)
            : (page == 0 || page == 5 ? reportTime : null);

        newOrder['actualCreatedAt'] = newOrder['created'];

        if (chosen != null) {
          newOrder['transactionTime'] = chosen.toIso8601String();
          newOrder['created'] = chosen.toIso8601String();
        }

        if (initialItem != null) {
          s.addItem(newOrder, initialItem);
        }

        active = newOrder['id'] as String;
        selectedTransactionTime = chosen;
      });

      if (saved && mounted) {
        refresh(() => page = 1);
      }
    }
  }

  Future<String?> prompt(
    String title,
    String initial, {
    bool numeric = false,
  }) {
    String value = initial;

    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextFormField(
          initialValue: initial,
          autofocus: true,
          keyboardType: numeric
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          onChanged: (v) => value = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, value),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> pay(Map<String, dynamic> o) async {
    if (busy || !mounted) return;

    String method = 'Cash';
    String received = (s.bill(o).total / 100).toStringAsFixed(2);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Collect ${money(s.bill(o).total)}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: method,
                items: ['Cash', 'Card', 'bKash', 'Nagad']
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setLocal(() => method = v!),
              ),
              if (method == 'Cash') ...[
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: received,
                  decoration: const InputDecoration(
                    labelText: 'Cash received (BDT)',
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (v) => received = v,
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirm payment'),
            ),
          ],
        ),
      ),
    );

    if (ok != true || !mounted) return;

    final amount = method == 'Cash' ? parseMoney(received) : s.bill(o).total;

    if (amount == null) {
      message('Enter a valid amount');
      return;
    }

    if (await change(() {
      s.pay(o, method, amount);
    })) {
      if (mounted) {
        refresh(() => selectedTransactionTime = null);
      }

      message('Payment saved. Change: ${money(o['change'] as int)}');

      if (s.autoPrint) {
        await printSafe(o);
      }
    }
  }

  void selectOrder(Map<String, dynamic> o) {
    refresh(() {
      active = o['id'] as String;

      selectedTransactionTime =
          !RestaurantStore.isOpen(o) ? null : orderOverride(o);

      page = 1;
    });
  }

  Future<String?> confirmReason(
    String title,
    String description,
    String action,
  ) async {
    String reason = '';

    return showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(description),
                const SizedBox(height: 12),
                TextField(
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Reason (required)',
                  ),
                  onChanged: (v) => update(() => reason = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Back'),
            ),
            FilledButton(
              onPressed: reason.trim().isEmpty
                  ? null
                  : () => Navigator.pop(ctx, reason.trim()),
              child: Text(action),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> cancelOrder(Map<String, dynamic> o) async {
    if (busy || !RestaurantStore.isOpen(o)) return;

    final reason = await confirmReason(
      'Cancel ${o['id']}',
      o['status'] == 'Draft'
          ? 'Reserved portions will be released.'
          : 'Kitchen will receive a cancellation alert. Prepared portions will not be restocked automatically.',
      'Confirm cancellation',
    );

    if (reason == null || !mounted) return;

    if (await change(() {
      s.cancel(o, reason: reason);

      if (active == o['id']) {
        active = null;
        selectedTransactionTime = null;
      }
    })) {
      message('Order ${o['id']} cancelled successfully');
    }
  }

  Future<void> refundOrder(Map<String, dynamic> o) async {
    if (busy || o['status'] != 'Paid') return;

    final reason = await confirmReason(
      'Record full refund ${o['id']}',
      'Return ${money(s.bill(o).total)} via the original payment method (${o['payment']}) before confirming. This records a refund only; it does not transfer money.',
      'Confirm refund issued',
    );

    if (reason == null || !mounted) return;

    if (await change(() {
      s.refund(o, reason);

      if (active == o['id']) {
        active = null;
        selectedTransactionTime = null;
      }
    })) {
      message('Refund recorded for ${o['id']}');
    }
  }

  Future<void> applyDiscount(Map<String, dynamic> o) async {
    if (busy || o['status'] != 'Draft') return;

    final v = await prompt(
      'Discount (BDT)',
      (s.bill(o).discount / 100).toStringAsFixed(2),
      numeric: true,
    );

    if (v == null || !mounted) return;

    final p = parseMoney(v);

    if (p == null || p > s.bill(o).subtotal) {
      message('Discount must not exceed the subtotal.');
      return;
    }

    await change(() => s.setDiscount(o, p));
  }

  Future<bool> addInlineItem(
    Map<String, dynamic> o,
    String name,
    String price,
    String qty,
  ) async {
    if (busy || o['status'] != 'Draft' || order != o) {
      return false;
    }

    final p = parseMoney(price);
    final q = int.tryParse(qty.trim());

    if (name.trim().isEmpty ||
        p == null ||
        p <= 0 ||
        q == null ||
        q < 1 ||
        q > 999) {
      message('Enter an item name, positive price and quantity (1–999).');
      return false;
    }

    return change(() => s.addCustom(o, name, p, q));
  }

  Future<void> editMenu([Map<String, dynamic>? m]) async {
    String name = m?['name'] ?? '';
    String cat = m?['category'] ?? '';

    String price =
        m == null ? '' : ((m['price'] as int) / 100).toStringAsFixed(2);

    String stock = m == null ? '0' : '${m['stock']}';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(m == null ? 'Add menu item' : 'Edit menu item'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: name,
                decoration: const InputDecoration(labelText: 'Name'),
                onChanged: (v) => name = v,
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: cat,
                decoration: const InputDecoration(labelText: 'Category'),
                onChanged: (v) => cat = v,
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: price,
                decoration: const InputDecoration(labelText: 'Price (BDT)'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (v) => price = v,
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: stock,
                decoration: const InputDecoration(
                  labelText: 'Available portions',
                ),
                keyboardType: TextInputType.number,
                onChanged: (v) => stock = v,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (ok != true || !mounted) return;

    final p = parseMoney(price);
    final n = int.tryParse(stock);

    if (name.trim().isEmpty ||
        cat.trim().isEmpty ||
        p == null ||
        p <= 0 ||
        n == null ||
        n < 0 ||
        n > 1000000) {
      message('Provide a valid name, category, positive price and stock');
      return;
    }

    await change(() {
      final item = {
        'id': m?['id'] ?? 'M-${DateTime.now().microsecondsSinceEpoch}',
        'name': name.trim(),
        'category': cat.trim(),
        'price': p,
        'stock': n,
      };

      if (m == null) {
        s.menu.add(item);
      } else {
        s.menu[s.menu.indexOf(m)] = item;
      }

      category = 'All';
    });
  }

  Future<void> choosePrinter() async {
    try {
      final devices = await pairedPrinters();

      if (!mounted) return;

      if (devices.isEmpty) {
        message(
          'No paired devices. Pair printer from Android Bluetooth settings.',
        );
        return;
      }

      final selected = await showDialog<String>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: const Text('Paired Bluetooth printers'),
          children: devices
              .map(
                (d) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, d['address'] as String),
                  child: Text('${d['name']} | ${d['address']}'),
                ),
              )
              .toList(),
        ),
      );

      if (selected != null && mounted) {
        await change(() => s.printerAddress = selected);
      }
    } catch (e) {
      message('Bluetooth unavailable: $e');
    }
  }

  SalesAnalytics get analytics => SalesAnalytics(s, transactionTime);

  List<Map<String, dynamic>> get paidOrders => analytics.paidOrders;

  List<Map<String, dynamic>> get openOrders => analytics.openOrders;

  Iterable<Map<String, dynamic>> get todayOrders => analytics.todayOrders;

  int totalSales(Iterable<Map<String, dynamic>> orders) =>
      analytics.totalSales(orders);

  Map<String, int> categoryRevenue() => analytics.categoryRevenue();

  Map<String, int> paymentMix() => analytics.paymentMix();

  List<MapEntry<String, int>> trendingItems() => analytics.trendingItems();

  Map<String, int> cashierSales() => analytics.cashierSales();

  List<double> hourlySeries(String metric) => analytics.hourlySeries(metric);
}
