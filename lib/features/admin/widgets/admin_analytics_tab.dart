import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/order_model.dart';
import '../../../providers/orders_provider.dart';
import '../../../providers/restaurant_provider.dart';

/// Admin analytics & reports overview.
class AdminAnalyticsTab extends ConsumerWidget {
  const AdminAnalyticsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final catalog = ref.watch(catalogProvider);

    final validOrders =
        orders.where((o) => o.status != OrderStatus.cancelled).toList();
    final revenue =
        validOrders.fold<double>(0, (sum, o) => sum + o.grandTotal);
    final avgOrder =
        validOrders.isEmpty ? 0.0 : revenue / validOrders.length;
    final openCount = catalog.restaurants.where((r) => r.isOpen).length;

    final Map<String, double> revenueByRest = {};
    for (final o in validOrders) {
      revenueByRest[o.restaurantName] =
          (revenueByRest[o.restaurantName] ?? 0) + o.grandTotal;
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 1.55,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            _KpiCard(
              title: 'Total Revenue',
              value: Formatters.currency(revenue),
              icon: Icons.payments_rounded,
              color: AppColors.primaryOrange,
            ),
            _KpiCard(
              title: 'Total Orders',
              value: '${orders.length}',
              icon: Icons.receipt_long_rounded,
              color: AppColors.vegGreen,
            ),
            _KpiCard(
              title: 'Avg Order Value',
              value: Formatters.currency(avgOrder),
              icon: Icons.trending_up_rounded,
              color: AppColors.info,
            ),
            _KpiCard(
              title: 'Open Kitchens',
              value: '$openCount / ${catalog.restaurants.length}',
              icon: Icons.storefront_rounded,
              color: AppColors.secondaryRed,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Revenue by Restaurant',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 14),
                if (revenueByRest.isEmpty)
                  const Text('No completed orders yet.')
                else
                  ...revenueByRest.entries.map((entry) {
                    final ratio = revenue == 0 ? 0.0 : (entry.value / revenue);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(entry.key,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              Text(Formatters.currency(entry.value),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 8,
                              color: AppColors.primaryOrange,
                              backgroundColor: AppColors.primaryOrange
                                  .withValues(alpha: 0.15),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order Status Breakdown',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 10),
                ...OrderStatus.values.map((s) {
                  final count = orders.where((o) => o.status == s).length;
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(s.label),
                    trailing: CircleAvatar(
                      radius: 14,
                      backgroundColor:
                          AppColors.primaryOrange.withValues(alpha: 0.14),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryOrange,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 24),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 18)),
                Text(title, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
