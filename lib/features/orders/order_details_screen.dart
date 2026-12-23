import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../models/order_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/orders_provider.dart';

/// Detailed breakdown of a single order with actions for track, cancel, reorder, and invoice.
class OrderDetailsScreen extends ConsumerWidget {
  final String orderId;

  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final order = orders.firstWhere(
      (o) => o.id == orderId,
      orElse: () => orders.first,
    );

    return Scaffold(
      appBar: AppBar(title: Text('Order ${order.id}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          order.restaurantName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      Chip(label: Text(order.status.label)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Placed on ${Formatters.dateTime(order.createdAt)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Divider(height: 22),
                  ...order.items.map(
                    (ci) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${ci.quantity}x ${ci.foodItem.name}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                ),
                                if (ci.customizationSummary.isNotEmpty)
                                  Text(
                                    ci.customizationSummary,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            Formatters.currency(ci.totalPrice),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 22),
                  _Line('Item Total', Formatters.currency(order.subtotal)),
                  if (order.discount > 0)
                    _Line('Discount', '- ${Formatters.currency(order.discount)}',
                        color: AppColors.vegGreen),
                  _Line(
                      'Delivery Fee',
                      order.deliveryFee == 0
                          ? 'FREE'
                          : Formatters.currency(order.deliveryFee)),
                  _Line('Packaging Fee',
                      Formatters.currency(order.packagingFee)),
                  _Line('Taxes (5% GST)', Formatters.currency(order.tax)),
                  const Divider(height: 20),
                  _Line('Grand Total', Formatters.currency(order.grandTotal),
                      bold: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Delivery Details',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                      '${order.deliveryAddress.label}: ${order.deliveryAddress.fullAddress}, ${order.deliveryAddress.city}'),
                  const SizedBox(height: 4),
                  Text('Phone: ${order.contactPhone}'),
                  Text(
                      'Payment: ${order.paymentMethod} (${order.paymentStatus})'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (order.status.isActive) ...[
            AppButton(
              label: 'Track Order Live',
              icon: Icons.location_searching_rounded,
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.orderTracking,
                arguments: order.id,
              ),
            ),
            if (order.status.canCancel) ...[
              const SizedBox(height: 12),
              AppButton(
                label: 'Cancel Order',
                isOutlined: true,
                onPressed: () async {
                  await ref
                      .read(ordersProvider.notifier)
                      .cancelOrder(order.id);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ],
          ] else ...[
            AppButton(
              label: 'Reorder Items',
              icon: Icons.replay_rounded,
              onPressed: () async {
                await ref
                    .read(cartProvider.notifier)
                    .replaceWithOrderItems(order.items);
                if (!context.mounted) return;
                Navigator.pushNamed(context, AppRoutes.cart);
              },
            ),
          ],
          const SizedBox(height: 12),
          AppButton(
            label: 'View / Download Invoice',
            isOutlined: true,
            icon: Icons.receipt_long_rounded,
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.invoice,
              arguments: order.id,
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;

  const _Line(this.label, this.value, {this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: bold ? Theme.of(context).textTheme.titleMedium : null,
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
