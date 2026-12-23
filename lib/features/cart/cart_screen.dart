import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../core/widgets/food_image.dart';
import '../../core/widgets/veg_indicator.dart';
import '../../providers/cart_provider.dart';
import '../../providers/restaurant_provider.dart';
import 'widgets/coupon_sheet.dart';

/// Shopping cart screen with quantity updates, coupons, and full price breakdown.
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _couponCtrl = TextEditingController();

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  void _applyTypedCoupon() {
    final code = _couponCtrl.text.trim().toUpperCase();
    if (code.isEmpty) return;
    final coupons = ref.read(catalogProvider).coupons;
    final match = coupons.where((c) => c.code.toUpperCase() == code);
    if (match.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid coupon code.')),
      );
      return;
    }
    final err = ref.read(cartProvider.notifier).applyCoupon(match.first);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(err ?? 'Coupon $code applied!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
        actions: [
          if (cart.items.isNotEmpty)
            TextButton(
              onPressed: () => ref.read(cartProvider.notifier).clearCart(),
              child: const Text('Clear'),
            ),
        ],
      ),
      body: cart.items.isEmpty
          ? EmptyStateWidget(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              subtitle:
                  'Add delicious dishes from nearby restaurants to get started.',
              actionLabel: 'Browse Restaurants',
              onAction: () => Navigator.pop(context),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
              children: [
                if (cart.activeRestaurantName != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.storefront_rounded,
                            color: AppColors.primaryOrange, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Ordering from ${cart.activeRestaurantName}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),

                // Cart Items
                ...cart.items.map(
                  (ci) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          FoodImage(
                            imageUrl: ci.foodItem.imageUrl,
                            width: 68,
                            height: 68,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    VegIndicator(
                                        isVeg: ci.foodItem.isVeg, size: 14),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        ci.foodItem.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall,
                                      ),
                                    ),
                                  ],
                                ),
                                if (ci.customizationSummary.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    ci.customizationSummary,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                                const SizedBox(height: 6),
                                Text(
                                  Formatters.currency(ci.totalPrice),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: AppColors.primaryOrange),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onTap: () => ref
                                          .read(cartProvider.notifier)
                                          .updateQuantity(
                                              ci.cartItemId, ci.quantity - 1),
                                      child: const Padding(
                                        padding: EdgeInsets.all(6),
                                        child: Icon(Icons.remove,
                                            size: 16,
                                            color: AppColors.primaryOrange),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6),
                                      child: Text(
                                        '${ci.quantity}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () => ref
                                          .read(cartProvider.notifier)
                                          .updateQuantity(
                                              ci.cartItemId, ci.quantity + 1),
                                      child: const Padding(
                                        padding: EdgeInsets.all(6),
                                        child: Icon(Icons.add,
                                            size: 16,
                                            color: AppColors.primaryOrange),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () => ref
                                    .read(cartProvider.notifier)
                                    .removeItem(ci.cartItemId),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(48, 28),
                                ),
                                child: const Text(
                                  'Remove',
                                  style: TextStyle(
                                      fontSize: 12, color: AppColors.error),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Coupon Box
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Offers & Coupons',
                                style: Theme.of(context).textTheme.titleSmall),
                            TextButton(
                              onPressed: () => showModalBottomSheet(
                                context: context,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(24)),
                                ),
                                builder: (_) => const CouponSheet(),
                              ),
                              child: const Text('View All Coupons'),
                            ),
                          ],
                        ),
                        if (cart.appliedCoupon != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.vegGreen.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.local_offer_rounded,
                                    color: AppColors.vegGreen, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${cart.appliedCoupon!.code} applied • Saved ${Formatters.currency(cart.discount)}',
                                    style: const TextStyle(
                                      color: AppColors.vegGreen,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close_rounded,
                                      size: 18),
                                  onPressed: () => ref
                                      .read(cartProvider.notifier)
                                      .removeCoupon(),
                                ),
                              ],
                            ),
                          )
                        else
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _couponCtrl,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  decoration: const InputDecoration(
                                    hintText: 'Enter coupon (e.g. WELCOME50)',
                                    isDense: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: _applyTypedCoupon,
                                child: const Text('Apply'),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Price Breakdown
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bill Summary',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 12),
                        _BillRow('Item Total', Formatters.currency(cart.subtotal)),
                        if (cart.discount > 0 &&
                            cart.appliedCoupon?.isFreeDelivery != true)
                          _BillRow(
                            'Coupon Discount (${cart.appliedCoupon?.code})',
                            '- ${Formatters.currency(cart.discount)}',
                            valueColor: AppColors.vegGreen,
                          ),
                        _BillRow(
                          'Delivery Charge',
                          cart.deliveryFee == 0
                              ? 'FREE'
                              : Formatters.currency(cart.deliveryFee),
                          valueColor:
                              cart.deliveryFee == 0 ? AppColors.vegGreen : null,
                        ),
                        _BillRow('Packaging Fee',
                            Formatters.currency(cart.packagingFee)),
                        _BillRow('GST & Taxes (5%)',
                            Formatters.currency(cart.tax)),
                        const Divider(height: 22),
                        _BillRow(
                          'Grand Total',
                          Formatters.currency(cart.grandTotal),
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: cart.items.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: AppButton(
                  label:
                      'Proceed to Checkout • ${Formatters.currency(cart.grandTotal)}',
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.checkout),
                ),
              ),
            ),
    );
  }
}

class _BillRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  const _BillRow(this.label, this.value, {this.valueColor, this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: bold
                ? Theme.of(context).textTheme.titleMedium
                : Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              fontSize: bold ? 16 : 14,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
