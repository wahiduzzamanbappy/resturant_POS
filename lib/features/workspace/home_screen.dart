import 'package:flutter/material.dart';
import 'package:supershop_app/features/orders/order_history_screen.dart';
import 'package:supershop_app/features/workspace/workspace_controller.dart';
import 'package:supershop_app/features/dashboard/dashboard_screen.dart';
import 'package:supershop_app/features/pos/pos_screen.dart';
import 'package:supershop_app/features/kitchen/kitchen_screen.dart';
import 'package:supershop_app/features/tables/tables_screen.dart';
import 'package:supershop_app/features/menu/menu_screen.dart';
import 'package:supershop_app/features/sales/sales_screen.dart';
import 'package:supershop_app/features/setup/setup_screen.dart';
import 'package:supershop_app/features/workspace/widgets/transaction_date_control.dart';
import 'package:supershop_app/features/workspace/widgets/workspace_sidebar.dart';
import 'package:supershop_app/features/workspace/widgets/workspace_header.dart';
import 'package:supershop_app/core/theme/app_colors.dart';

class Home extends WorkspaceHost {
  const Home({super.key, required super.store});
  @override
  HomeState createState() => HomeState();
}

class HomeState extends WorkspaceController {
  static const labels = [
    'Dashboard',
    'POS',
    'Kitchen',
    'Tables',
    'Menu',
    'Sales',
    'Setup',
    'Order History'
  ];
  static const icons = [
    Icons.dashboard_rounded,
    Icons.point_of_sale_rounded,
    Icons.soup_kitchen_rounded,
    Icons.table_restaurant_rounded,
    Icons.restaurant_menu_rounded,
    Icons.receipt_long_rounded,
    Icons.settings_rounded,
    Icons.history_rounded,
  ];

  Widget transactionDateControl({bool compact = false}) {
    final current = page == 1 ? order : null;
    final locked = current != null &&
        ['Paid', 'Cancelled', 'Refunded'].contains(current['status']);
    final override = orderOverride(current);
    final value = locked
        ? DateTime.tryParse((current?['paidAt'] ?? current?['created'] ?? '')
                    .toString())
                ?.toLocal() ??
            transactionTime
        : override ?? transactionTime;
    return TransactionDateControl(
        value: value,
        compact: compact,
        onPick: busy || locked ? null : pickTransactionTime,
        onReset: busy ||
                locked ||
                ((page == 1 ? selectedTransactionTime : reportTime) == null &&
                    override == null)
            ? null
            : () => setTransactionTime(null));
  }

  @override
  Widget build(BuildContext context) {
    final body = switch (page) {
      0 => DashboardScreen(controller: this),
      1 => PosScreen(controller: this),
      2 => KitchenScreen(controller: this),
      3 => TablesScreen(controller: this),
      4 => MenuScreen(controller: this),
      5 => SalesScreen(controller: this),
      6 => SetupScreen(controller: this),
      _ => OrderHistoryScreen(controller: this),
    };

    return LayoutBuilder(
      builder: (context, c) {
        final desktop = c.maxWidth >= 1000 && c.maxHeight >= 620;
        final sidebar = WorkspaceSidebar(
            page: page,
            labels: labels,
            icons: icons,
            restaurant: s.restaurant,
            cashierName: s.cashierName,
            onSelected: (i) => navigate(i));
        final topBar = WorkspaceHeader(
            title: labels[page],
            restaurant: s.restaurant,
            dateControl: transactionDateControl());
        if (desktop) {
          return Scaffold(
            body: Row(
              children: [
                sidebar,
                Expanded(
                  child: Column(
                    children: [
                      topBar,
                      Expanded(child: body),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(labels[page]),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            actions: [transactionDateControl(compact: true)],
          ),
          drawer: Drawer(
              child: SafeArea(
                  child: ListView(children: [
            for (var i = 0; i < labels.length; i++)
              ListTile(
                  leading: Icon(icons[i]),
                  title: Text(labels[i]),
                  selected: page == i,
                  onTap: () {
                    Navigator.pop(context);
                    navigate(i);
                  })
          ]))),
          body: body,
        );
      },
    );
  }
}
