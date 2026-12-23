import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/order_model.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/orders_provider.dart';

/// Live order management tab allowing admins to advance statuses & assign riders.
class AdminOrdersTab extends ConsumerWidget {
  const AdminOrdersTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final partners = ref.watch(deliveryPartnersProvider);

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final order = orders[i];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('${order.id} • ${order.customerName}',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    const Spacer(),
                    Text(Formatters.currency(order.grandTotal),
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${order.restaurantName} • ${order.items.length} item(s)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<OrderStatus>(
                        value: order.status,
                        decoration: const InputDecoration(
                          labelText: 'Order Status',
                          isDense: true,
                        ),
                        items: OrderStatus.values
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(s.label,
                                    style: const TextStyle(fontSize: 13)),
                              ),
                            )
                            .toList(),
                        onChanged: (s) {
                          if (s != null) {
                            ref
                                .read(ordersProvider.notifier)
                                .updateOrderStatus(order.id, s);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: order.deliveryPartner?.id ?? partners.first.id,
                        decoration: const InputDecoration(
                          labelText: 'Rider',
                          isDense: true,
                        ),
                        items: partners
                            .map(
                              (p) => DropdownMenuItem(
                                value: p.id,
                                child: Text(p.name,
                                    style: const TextStyle(fontSize: 13)),
                              ),
                            )
                            .toList(),
                        onChanged: (pid) {
                          final rider =
                              partners.where((p) => p.id == pid).firstOrNull;
                          if (rider != null) {
                            ref
                                .read(ordersProvider.notifier)
                                .assignDeliveryPartner(order.id, rider);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
