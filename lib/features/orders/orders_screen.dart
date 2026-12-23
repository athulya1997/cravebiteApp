import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../core/widgets/food_image.dart';
import '../../models/order_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/orders_provider.dart';

/// Order history screen split into Current (active) and Previous orders.
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final activeOrders = orders.where((o) => o.status.isActive).toList();
    final pastOrders = orders.where((o) => !o.status.isActive).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Orders'),
          automaticallyImplyLeading: false,
          bottom: const TabBar(
            indicatorColor: AppColors.primaryOrange,
            labelColor: AppColors.primaryOrange,
            tabs: [
              Tab(text: 'Current Orders'),
              Tab(text: 'Previous Orders'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OrderListView(
              orders: activeOrders,
              emptyTitle: 'No active orders',
              emptySubtitle:
                  'Hungry? Explore top restaurants near you and place your next order.',
              onExplore: () =>
                  ref.read(bottomNavIndexProvider.notifier).state = 0,
            ),
            _OrderListView(
              orders: pastOrders,
              emptyTitle: 'No past orders yet',
              emptySubtitle: 'Your completed and cancelled orders will appear here.',
              onExplore: () =>
                  ref.read(bottomNavIndexProvider.notifier).state = 0,
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderListView extends ConsumerWidget {
  final List<OrderModel> orders;
  final String emptyTitle;
  final String emptySubtitle;
  final VoidCallback onExplore;

  const _OrderListView({
    required this.orders,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.onExplore,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (orders.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.receipt_long_outlined,
        title: emptyTitle,
        subtitle: emptySubtitle,
        actionLabel: 'Order Food',
        onAction: onExplore,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final order = orders[i];
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.orderDetails,
              arguments: order.id,
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      FoodImage(
                        imageUrl: order.restaurantImage,
                        width: 54,
                        height: 54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.restaurantName,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${order.id} • ${Formatters.shortDate(order.createdAt)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: (order.status == OrderStatus.cancelled
                                  ? AppColors.error
                                  : order.status == OrderStatus.delivered
                                      ? AppColors.vegGreen
                                      : AppColors.primaryOrange)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          order.status.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: order.status == OrderStatus.cancelled
                                ? AppColors.error
                                : order.status == OrderStatus.delivered
                                    ? AppColors.vegGreen
                                    : AppColors.primaryOrange,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Text(
                    order.items
                        .map((e) => '${e.quantity}x ${e.foodItem.name}')
                        .join(', '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        Formatters.currency(order.grandTotal),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const Spacer(),
                      if (order.status.isActive) ...[
                        if (order.status.canCancel)
                          TextButton(
                            onPressed: () => ref
                                .read(ordersProvider.notifier)
                                .cancelOrder(order.id),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(color: AppColors.error),
                            ),
                          ),
                        ElevatedButton.icon(
                          onPressed: () => Navigator.pushNamed(
                            context,
                            AppRoutes.orderTracking,
                            arguments: order.id,
                          ),
                          icon: const Icon(Icons.location_on_outlined, size: 17),
                          label: const Text('Track'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                          ),
                        ),
                      ] else ...[
                        OutlinedButton(
                          onPressed: () => Navigator.pushNamed(
                            context,
                            AppRoutes.invoice,
                            arguments: order.id,
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                          ),
                          child: const Text('Invoice'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () async {
                            await ref
                                .read(cartProvider.notifier)
                                .replaceWithOrderItems(order.items);
                            if (!context.mounted) return;
                            Navigator.pushNamed(context, AppRoutes.cart);
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                          ),
                          child: const Text('Reorder'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
