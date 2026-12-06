import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:supershop_app/domain/models/bill.dart';
export 'package:supershop_app/domain/models/bill.dart';
export 'package:supershop_app/core/utils/money.dart';

class RestaurantStore {
  RestaurantStore(this.prefs);
  final SharedPreferences prefs;
  static const key = 'restaurant_pos_v2';

  List<Map<String, dynamic>> menu = [
    {
      'id': 'm1',
      'name': 'Chicken Biryani',
      'category': 'Main course',
      'price': 25000,
      'stock': 30
    },
    {
      'id': 'm2',
      'name': 'Beef Tehari',
      'category': 'Main course',
      'price': 28000,
      'stock': 25
    },
    {
      'id': 'm3',
      'name': 'Chicken Burger',
      'category': 'Snacks',
      'price': 18000,
      'stock': 20
    },
    {
      'id': 'm4',
      'name': 'French Fries',
      'category': 'Snacks',
      'price': 10000,
      'stock': 30
    },
    {
      'id': 'm5',
      'name': 'Lemonade',
      'category': 'Drinks',
      'price': 8000,
      'stock': 40
    },
    {
      'id': 'm6',
      'name': 'Tea',
      'category': 'Drinks',
      'price': 4000,
      'stock': 50
    },
    {
      'id': 'm7',
      'name': 'Firni',
      'category': 'Desserts',
      'price': 9000,
      'stock': 20
    },
    {
      'id': 'm8',
      'name': 'Chicken Soup',
      'category': 'Starters',
      'price': 15000,
      'stock': 15
    },
  ];

  List<Map<String, dynamic>> orders = [];
  int sequence = 0;

  String restaurant = 'My Restaurant';
  int vatBps = 0;
  String address = '';
  String phone = '';
  String footer = 'Thank you for visiting!';
  String printerAddress = '';
  String printMode = 'System PDF';
  int paperWidth = 80;
  bool autoPrint = true;
  String cashierName = 'Counter 1';
  bool showQrOnReceipt = true;

  Map<String, dynamic> get branding => {
        'restaurant': restaurant,
        'address': address,
        'phone': phone,
        'footer': footer,
        'cashierName': cashierName,
      };

  Map<String, dynamic> toJson() => {
        'menu': menu,
        'orders': orders,
        'sequence': sequence,
        'restaurant': restaurant,
        'vatBps': vatBps,
        'address': address,
        'phone': phone,
        'footer': footer,
        'printerAddress': printerAddress,
        'printMode': printMode,
        'paperWidth': paperWidth,
        'autoPrint': autoPrint,
        'cashierName': cashierName,
        'showQrOnReceipt': showQrOnReceipt,
      };

  void load() {
    final raw = prefs.getString(key) ?? prefs.getString('restaurant_pos_v1');
    if (raw != null) restore(raw);
  }

  void restore(String raw) {
    final data = jsonDecode(raw) as Map<String, dynamic>;
    menu = List<Map<String, dynamic>>.from(data['menu'] as List? ?? const []);
    orders =
        List<Map<String, dynamic>>.from(data['orders'] as List? ?? const []);
    sequence = data['sequence'] as int? ?? 0;
    for (final order in orders) {
      final id = (order['id'] ?? '').toString();
      final n = id.startsWith('ORD-') ? int.tryParse(id.substring(4)) : null;
      if (n != null && n > sequence) sequence = n;
    }
    restaurant = data['restaurant'] as String? ?? 'My Restaurant';
    vatBps = data['vatBps'] as int? ?? 0;
    address = data['address'] as String? ?? '';
    phone = data['phone'] as String? ?? '';
    footer = data['footer'] as String? ?? 'Thank you for visiting!';
    printerAddress = data['printerAddress'] as String? ?? '';
    printMode = data['printMode'] as String? ?? 'System PDF';
    paperWidth = data['paperWidth'] == 58 ? 58 : 80;
    autoPrint = data['autoPrint'] as bool? ?? true;
    cashierName = data['cashierName'] as String? ?? 'Counter 1';
    showQrOnReceipt = data['showQrOnReceipt'] as bool? ?? true;
  }

  Future<void> save() async {
    if (!await prefs.setString(key, jsonEncode(toJson()))) {
      throw StateError('Could not save POS data');
    }
  }

  static bool isOpen(Map<String, dynamic> o) =>
      ['Draft', 'Preparing', 'Ready'].contains(o['status']);

  Map<String, dynamic> newOrder(String type, String table) {
    if (!['Dine-in', 'Takeaway', 'Delivery'].contains(type))
      throw StateError('Invalid order type');
    if (type == 'Dine-in' &&
        (table.isEmpty ||
            (int.tryParse(table) ?? 0) < 1 ||
            (int.tryParse(table) ?? 0) > 12))
      throw StateError('Select a valid table');
    if (type == 'Dine-in' &&
        orders.any(
            (o) => o['type'] == type && o['table'] == table && isOpen(o))) {
      throw StateError('Table already has an open order');
    }
    final now = DateTime.now().toIso8601String();
    final o = <String, dynamic>{
      'id': 'ORD-${++sequence}',
      'type': type,
      'table': type == 'Dine-in' ? table : '',
      'status': 'Draft',
      'created': now,
      'actualCreatedAt': now,
      'lines': <Map<String, dynamic>>[],
      'discount': 0,
      'vatBps': vatBps,
      'note': '',
      'createdBy': cashierName,
    };
    orders.add(o);
    return o;
  }

  List<Map<String, dynamic>> lines(Map<String, dynamic> o) =>
      List<Map<String, dynamic>>.from(o['lines'] as List? ?? const []);

  Bill bill(Map<String, dynamic> o) => Bill(
        lines(o).fold<int>(
            0, (sum, l) => sum + (l['price'] as int) * (l['qty'] as int)),
        o['discount'] as int? ?? 0,
        o['vatBps'] as int? ?? 0,
      );

  void addItem(Map<String, dynamic> o, Map<String, dynamic> item) {
    if (o['status'] != 'Draft')
      throw StateError('Only draft orders can be edited');
    if ((item['stock'] as int) <= 0) throw StateError('Item sold out');
    final list = lines(o);
    final i = list.indexWhere((l) => l['id'] == item['id']);
    if (i < 0) {
      list.add({
        'id': item['id'],
        'name': item['name'],
        'price': item['price'],
        'qty': 1,
        'category': item['category']
      });
    } else {
      list[i]['qty'] = (list[i]['qty'] as int) + 1;
    }
    item['stock'] = (item['stock'] as int) - 1;
    o['lines'] = list;
  }

  void addCustom(Map<String, dynamic> o, String name, int price, int qty) {
    if (o['status'] != 'Draft' ||
        name.trim().isEmpty ||
        price <= 0 ||
        qty < 1 ||
        qty > 999) {
      throw StateError('Invalid custom item');
    }
    final list = lines(o);
    list.add({
      'id': 'C-${DateTime.now().microsecondsSinceEpoch}-${list.length}',
      'name': name.trim(),
      'price': price,
      'qty': qty,
      'custom': true,
      'category': 'Custom',
    });
    o['lines'] = list;
  }

  void removeItem(Map<String, dynamic> o, Map<String, dynamic> line) {
    if (o['status'] != 'Draft')
      throw StateError('Only draft orders can be edited');
    final list = lines(o);
    final i = list.indexWhere((l) => l['id'] == line['id']);
    if (i < 0) return;
    if (list[i]['custom'] != true) {
      final item = menu.firstWhere((m) => m['id'] == line['id']);
      item['stock'] = (item['stock'] as int) + 1;
    }
    if (list[i]['qty'] == 1) {
      list.removeAt(i);
    } else {
      list[i]['qty'] = (list[i]['qty'] as int) - 1;
    }
    o['lines'] = list;
    o['discount'] = bill(o).discount;
  }

  void setDiscount(Map<String, dynamic> o, int value) {
    if (o['status'] != 'Draft')
      throw StateError('Only draft orders can be edited');
    o['discount'] = value.clamp(0, bill(o).subtotal).toInt();
  }

  void send(Map<String, dynamic> o) {
    if (o['status'] != 'Draft' || lines(o).isEmpty)
      throw StateError('Add items first');
    o['status'] = 'Preparing';
    o['sentAt'] = DateTime.now().toIso8601String();
  }

  void ready(Map<String, dynamic> o) {
    if (o['status'] != 'Preparing') throw StateError('Invalid kitchen status');
    o['status'] = 'Ready';
    o['readyAt'] = DateTime.now().toIso8601String();
  }

  void cancel(Map<String, dynamic> o, {String reason = 'Order cancelled'}) {
    if (!isOpen(o)) throw StateError('Only open orders can be cancelled');
    if (reason.trim().isEmpty)
      throw StateError('Cancellation reason is required');
    final previous = o['status'];
    // Only unprepared draft portions can safely return to available stock.
    if (previous == 'Draft')
      for (final l in lines(o)) {
        if (l['custom'] == true) continue;
        final m = menu.firstWhere((m) => m['id'] == l['id']);
        m['stock'] = (m['stock'] as int) + (l['qty'] as int);
      }
    o['status'] = 'Cancelled';
    o['cancelledFrom'] = previous;
    o['cancelledAt'] = DateTime.now().toIso8601String();
    o['cancelledBy'] = cashierName;
    o['cancelReason'] = reason.trim();
    o['stockReleased'] = previous == 'Draft';
    o['kitchenCancellationPending'] = previous != 'Draft';
  }

  void acknowledgeCancellation(Map<String, dynamic> o) {
    if (o['status'] != 'Cancelled' || o['kitchenCancellationPending'] != true) {
      throw StateError('No pending cancellation');
    }
    o['kitchenCancellationPending'] = false;
    o['kitchenAcknowledgedAt'] = DateTime.now().toIso8601String();
    o['kitchenAcknowledgedBy'] = cashierName;
  }

  void refund(Map<String, dynamic> o, String reason) {
    if (o['status'] != 'Paid')
      throw StateError('Only paid orders can be refunded');
    if (reason.trim().isEmpty) throw StateError('Refund reason is required');
    o['status'] = 'Refunded';
    o['refundAmount'] = bill(o).total;
    o['refundedAt'] = DateTime.now().toIso8601String();
    o['refundedBy'] = cashierName;
    o['refundReason'] = reason.trim();
    // Prepared/sold food is not automatically returned to stock.
  }

  void pay(Map<String, dynamic> o, String method, int received) {
    if (o['status'] != 'Ready' && o['status'] != 'Draft') {
      throw StateError('Order must be ready or a quick bill');
    }
    if (lines(o).isEmpty) throw StateError('Add items first');
    final b = bill(o);
    if (received < b.total || (method != 'Cash' && received != b.total)) {
      throw StateError('Invalid payment amount');
    }
    if (!['Cash', 'Card', 'bKash', 'Nagad'].contains(method))
      throw StateError('Invalid payment method');
    final actualPaidAt = DateTime.now();
    final chosen = DateTime.tryParse((o['transactionTime'] ?? '').toString());
    if (chosen != null && chosen.isAfter(actualPaidAt))
      throw StateError('Future transaction times are not allowed');
    o['status'] = 'Paid';
    o['payment'] = method;
    o['received'] = received;
    o['change'] = received - b.total;
    o['actualPaidAt'] = actualPaidAt.toIso8601String();
    o['paidAt'] = (chosen ?? actualPaidAt).toIso8601String();
    o.addAll(branding);
    o['discount'] = b.discount;
    o['receiptQr'] = receiptQr(o);
  }

  String receiptQr(Map<String, dynamic> o) {
    final b = bill(o);
    return [
      'invoice=${o['id']}',
      'restaurant=${o['restaurant'] ?? restaurant}',
      'type=${o['type']}',
      'table=${o['table'] ?? ''}',
      'total=${(b.total / 100).toStringAsFixed(2)}',
      'paidAt=${o['paidAt'] ?? o['created']}',
      'phone=${o['phone'] ?? phone}'
    ].join('|');
  }
}
