import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../providers/orders_provider.dart';

/// Formatted tax invoice screen with copy and simulated PDF download.
class InvoiceScreen extends ConsumerWidget {
  final String orderId;

  const InvoiceScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final order = orders.firstWhere(
      (o) => o.id == orderId,
      orElse: () => orders.first,
    );

    final invoiceText = '''
CRAVEBITE TAX INVOICE
Invoice #: INV-${order.id}
Date: ${Formatters.dateTime(order.createdAt)}
Customer: ${order.customerName}
Restaurant: ${order.restaurantName}
Payment: ${order.paymentMethod} (${order.paymentStatus})
--------------------------------
${order.items.map((e) => '${e.quantity}x ${e.foodItem.name} - ${Formatters.currency(e.totalPrice)}').join('\n')}
--------------------------------
Subtotal: ${Formatters.currency(order.subtotal)}
Discount: -${Formatters.currency(order.discount)}
Delivery: ${Formatters.currency(order.deliveryFee)}
Packaging: ${Formatters.currency(order.packagingFee)}
GST (5%): ${Formatters.currency(order.tax)}
GRAND TOTAL: ${Formatters.currency(order.grandTotal)}
''';

    return Scaffold(
      appBar: AppBar(title: const Text('Tax Invoice')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'CraveBite',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                          color: AppColors.primaryOrange,
                        ),
                      ),
                      Text(
                        'INV-${order.id}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Issued: ${Formatters.dateTime(order.createdAt)}',
                      style: Theme.of(context).textTheme.bodySmall),
                  const Divider(height: 24),
                  Text('Billed To: ${order.customerName}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text('${order.deliveryAddress.fullAddress}, ${order.deliveryAddress.city}'),
                  const SizedBox(height: 10),
                  Text('Fulfilled By: ${order.restaurantName}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const Divider(height: 24),
                  ...order.items.map(
                    (ci) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                              child: Text('${ci.quantity} x ${ci.foodItem.name}')),
                          Text(Formatters.currency(ci.totalPrice)),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 24),
                  _Row('Subtotal', Formatters.currency(order.subtotal)),
                  if (order.discount > 0)
                    _Row('Discount', '- ${Formatters.currency(order.discount)}'),
                  _Row('Delivery Fee', Formatters.currency(order.deliveryFee)),
                  _Row('Packaging', Formatters.currency(order.packagingFee)),
                  _Row('GST (5%)', Formatters.currency(order.tax)),
                  const Divider(height: 20),
                  _Row('Total Paid', Formatters.currency(order.grandTotal),
                      bold: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Download Invoice Receipt',
            icon: Icons.download_rounded,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: invoiceText));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Invoice INV-${order.id} saved & copied to clipboard!',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const _Row(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: bold ? const TextStyle(fontWeight: FontWeight.w800) : null),
          Text(value,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
        ],
      ),
    );
  }
}
