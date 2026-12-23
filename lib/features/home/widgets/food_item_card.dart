import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/food_image.dart';
import '../../../core/widgets/veg_indicator.dart';
import '../../../models/food_item_model.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/favorites_provider.dart';

/// Compact dish card with inline +ADD / stepper and restaurant conflict guard.
class FoodItemCard extends ConsumerWidget {
  final FoodItemModel item;
  final VoidCallback onTap;
  final bool horizontal;

  const FoodItemCard({
    super.key,
    required this.item,
    required this.onTap,
    this.horizontal = false,
  });

  Future<void> _handleAdd(BuildContext context, WidgetRef ref) async {
    if (!item.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This item is currently sold out.')),
      );
      return;
    }

    final cartNotifier = ref.read(cartProvider.notifier);
    if (cartNotifier.hasRestaurantConflict(item)) {
      final activeName =
          ref.read(cartProvider).activeRestaurantName ?? 'another restaurant';
      final replace = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Replace cart items?'),
          content: Text(
            'Your cart contains dishes from $activeName. Do you want to discard those and add ${item.name} from ${item.restaurantName}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep Current'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Replace Cart'),
            ),
          ],
        ),
      );
      if (replace != true) return;
      await cartNotifier.addItem(
        foodItem: item,
        selectedSize: item.sizes.isNotEmpty ? item.sizes.first : null,
        replaceExistingCart: true,
      );
    } else {
      await cartNotifier.addItem(
        foodItem: item,
        selectedSize: item.sizes.isNotEmpty ? item.sizes.first : null,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final qty = ref.watch(cartProvider.select((cart) => cart.items
        .where((c) => c.foodItem.id == item.id)
        .fold(0, (s, c) => s + c.quantity)));
    final isFav = ref.watch(favoritesProvider).foodIds.contains(item.id);

    if (horizontal) {
      return GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 196,
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    FoodImage(
                      imageUrl: item.imageUrl,
                      height: 118,
                      width: double.infinity,
                      borderRadius: BorderRadius.zero,
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () => ref
                            .read(favoritesProvider.notifier)
                            .toggleFood(item.id),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.48),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 16,
                            color: isFav ? AppColors.secondaryRed : Colors.white,
                          ),
                        ),
                      ),
                    ),
                    if (item.isBestSeller)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryOrange,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'BESTSELLER',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 9.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          VegIndicator(isVeg: item.isVeg, size: 14),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              item.restaurantName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            Formatters.currency(item.price),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          const Spacer(),
                          _AddOrStepper(
                            qty: qty,
                            isAvailable: item.isAvailable,
                            onAdd: () => _handleAdd(context, ref),
                            onDecrement: () => ref
                                .read(cartProvider.notifier)
                                .decrementFood(item.id),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        VegIndicator(isVeg: item.isVeg),
                        const SizedBox(width: 8),
                        if (item.isBestSeller)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color:
                                  AppColors.primaryOrange.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Text(
                              'Bestseller',
                              style: TextStyle(
                                color: AppColors.primaryOrange,
                                fontWeight: FontWeight.w700,
                                fontSize: 10.5,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(item.name,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          Formatters.currency(item.price),
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        if (item.originalPrice != null) ...[
                          const SizedBox(width: 6),
                          Text(
                            Formatters.currency(item.originalPrice!),
                            style: const TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: Colors.grey,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                        const SizedBox(width: 10),
                        const Icon(Icons.star_rounded,
                            size: 15, color: AppColors.ratingAmber),
                        const SizedBox(width: 2),
                        Text(
                          item.rating.toStringAsFixed(1),
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                children: [
                  Stack(
                    children: [
                      FoodImage(
                        imageUrl: item.imageUrl,
                        width: 108,
                        height: 98,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: GestureDetector(
                          onTap: () => ref
                              .read(favoritesProvider.notifier)
                              .toggleFood(item.id),
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.45),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isFav
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 15,
                              color:
                                  isFav ? AppColors.secondaryRed : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _AddOrStepper(
                    qty: qty,
                    isAvailable: item.isAvailable,
                    onAdd: () => _handleAdd(context, ref),
                    onDecrement: () =>
                        ref.read(cartProvider.notifier).decrementFood(item.id),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddOrStepper extends StatelessWidget {
  final int qty;
  final bool isAvailable;
  final VoidCallback onAdd;
  final VoidCallback onDecrement;

  const _AddOrStepper({
    required this.qty,
    required this.isAvailable,
    required this.onAdd,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    if (!isAvailable) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Text(
          'Sold Out',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        ),
      );
    }

    if (qty == 0) {
      return InkWell(
        onTap: onAdd,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primaryOrange.withValues(alpha: 0.12),
            border: Border.all(color: AppColors.primaryOrange),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            'ADD +',
            style: TextStyle(
              color: AppColors.primaryOrange,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryOrange,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onDecrement,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              child: Icon(Icons.remove, size: 15, color: Colors.white),
            ),
          ),
          Text(
            '$qty',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
            ),
          ),
          InkWell(
            onTap: onAdd,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              child: Icon(Icons.add, size: 15, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
