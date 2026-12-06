import 'package:flutter/material.dart';
import 'package:supershop_app/features/workspace/workspace_controller.dart';
import 'package:supershop_app/data/restaurant_store.dart';
import 'package:supershop_app/core/theme/app_colors.dart';
import 'dart:math' as math;
import 'package:supershop_app/features/dashboard/widgets/info_stat_card.dart';
import 'package:supershop_app/features/dashboard/widgets/ring_revenue_card.dart';
import 'package:supershop_app/features/dashboard/widgets/metric_data.dart';
import 'package:supershop_app/features/dashboard/widgets/metric_block_card.dart';
import 'package:supershop_app/shared/widgets/panel.dart';
import 'package:supershop_app/shared/widgets/soft_pill.dart';
import 'package:supershop_app/shared/widgets/legend_dot.dart';
import 'package:supershop_app/features/dashboard/widgets/person_row.dart';
import 'package:supershop_app/features/dashboard/widgets/dish_row.dart';
import 'package:supershop_app/features/dashboard/widgets/progress_row.dart';
import 'package:supershop_app/features/dashboard/widgets/trend_chart.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.controller});
  final WorkspaceController controller;
  @override
  Widget build(BuildContext context) {
    final totalToday = controller.totalSales(controller.todayOrders);
    final revByCategory = controller.categoryRevenue().entries.toList();
    final dineMix = controller.paymentMix();
    final open = controller.openOrders.length;
    final ordersToday = controller.todayOrders.length;
    final avg = ordersToday == 0 ? 0 : totalToday ~/ ordersToday;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sales Dashboard',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  const Text(
                      'Sales and top-performing menu items for the selected date.'),
                ],
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
                onPressed: controller.createOrder,
                icon: const Icon(Icons.add),
                label: const Text('New order')),
          ],
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, c) {
            final desktop = c.maxWidth >= 820;
            final cards = [
              InfoStatCard(
                  title: 'Daily gross sales',
                  value: money(totalToday),
                  subtitle: '${ordersToday} paid orders on selected date',
                  icon: Icons.show_chart_rounded,
                  accent: AppColors.mutedGreen,
                  trend: controller.hourlySeries('revenue')),
              RingRevenueCard(
                  title: 'Gross Revenue',
                  valueLabel: money(totalToday),
                  series: dineMix),
              MetricBlockCard(metrics: [
                MetricData('Open Orders', '$open', Colors.red.shade700),
                MetricData(
                    'Refunds',
                    money(controller.analytics.dayRefundTotal),
                    Colors.red.shade700),
                MetricData(
                    'Net Sales',
                    money(totalToday - controller.analytics.dayRefundTotal),
                    AppColors.primary),
                MetricData('Avg Ticket', money(avg), AppColors.amber),
                MetricData('Menu Items', '${controller.s.menu.length}',
                    AppColors.positive),
              ]),
            ];
            if (desktop) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cards[0]),
                  const SizedBox(width: 16),
                  Expanded(child: cards[1]),
                  const SizedBox(width: 16),
                  Expanded(child: cards[2]),
                ],
              );
            }
            return Column(children: [
              for (final card in cards) ...[card, const SizedBox(height: 16)]
            ]);
          },
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, c) {
            final desktop = c.maxWidth >= 1000;
            final left = Panel(
              title: 'Hourly trend (relative scale)',
              trailing: SoftPill(label: 'Selected day'),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  SizedBox(
                      height: 170,
                      child: TrendChart(series: [
                        controller.hourlySeries('revenue'),
                        controller.hourlySeries('orders'),
                        controller.hourlySeries('discount')
                      ])),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: const [
                      LegendDot(color: AppColors.amber, label: 'Revenue'),
                      SizedBox(width: 12),
                      LegendDot(
                          color: AppColors.trendOrders, label: 'Paid orders'),
                      SizedBox(width: 12),
                      LegendDot(color: AppColors.delivery, label: 'Discount'),
                    ],
                  )
                ],
              ),
            );
            final mid = Panel(
              title: 'Cashier sales',
              trailing: const SoftPill(label: 'Selected day'),
              child: Column(children: [
                if (controller.cashierSales().isEmpty)
                  const Text('No paid orders on selected date'),
                for (final e
                    in (controller.cashierSales().entries.toList()
                      ..sort((a, b) => b.value.compareTo(a.value))))
                  PersonRow(
                      name: e.key, role: 'Cashier', value: money(e.value)),
              ]),
            );
            final right = Panel(
              title: 'Trending Dishes',
              trailing: SoftPill(label: 'Selected day'),
              child: Column(
                children: [
                  if (controller.trendingItems().isEmpty)
                    const Text('No paid items today'),
                  for (final e in controller.trendingItems())
                    DishRow(name: e.key, count: e.value.toString(), tag: 'Food')
                ],
              ),
            );
            if (desktop) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: left),
                  const SizedBox(width: 16),
                  Expanded(flex: 3, child: mid),
                  const SizedBox(width: 16),
                  Expanded(flex: 3, child: right),
                ],
              );
            }
            return Column(children: [
              left,
              const SizedBox(height: 16),
              mid,
              const SizedBox(height: 16),
              right
            ]);
          },
        ),
        const SizedBox(height: 18),
        Panel(
          title: 'Category gross item sales',
          child: Column(
            children: [
              if (revByCategory.isEmpty) const Text('No paid items today'),
              for (final entry in revByCategory.take(6))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ProgressRow(
                    label: entry.key,
                    value: money(entry.value),
                    progress: revByCategory.isEmpty ||
                            revByCategory.every((e) => e.value <= 0)
                        ? 0.0
                        : entry.value /
                            revByCategory.map((e) => e.value).reduce(math.max),
                  ),
                )
            ],
          ),
        )
      ],
    );
  }
}
