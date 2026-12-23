import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/food_image.dart';
import '../../core/widgets/rating_badge.dart';
import '../../core/widgets/veg_indicator.dart';
import '../../models/food_item_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/restaurant_provider.dart';

/// Full dish detail page with size customization, add-ons, quantity, and cart CTA.
class FoodDetailsScreen extends ConsumerStatefulWidget {
  final String foodId;

  const FoodDetailsScreen({super.key, required this.foodId});

  @override
  ConsumerState<FoodDetailsScreen> createState() => _FoodDetailsScreenState();
}

class _FoodDetailsScreenState extends ConsumerState<FoodDetailsScreen> {
  FoodCustomizationOption? _selectedSize;
  final Set<String> _selectedAddOnIds = {};
  int _quantity = 1;
  final _noteCtrl = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    final item = catalog.foodItems.firstWhere(
      (f) => f.id == widget.foodId,
      orElse: () => catalog.foodItems.first,
    );

    if (!_initialized && item.sizes.isNotEmpty) {
      _selectedSize = item.sizes.first;
      _initialized = true;
    }

    final isFav = ref.watch(favoritesProvider).foodIds.contains(item.id);
    final chosenAddOns =
        item.addOns.where((a) => _selectedAddOnIds.contains(a.id)).toList();

    final unitPrice = item.price +
        (_selectedSize?.extraPrice ?? 0) +
        chosenAddOns.fold<double>(0, (s, a) => s + a.price);
    final totalPrice = unitPrice * _quantity;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: FoodImage(
                imageUrl: item.imageUrl,
                borderRadius: BorderRadius.zero,
              ),
            ),
            actions: [
              IconButton(
                onPressed: () =>
                    ref.read(favoritesProvider.notifier).toggleFood(item.id),
                icon: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav ? AppColors.secondaryRed : Colors.white,
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      VegIndicator(isVeg: item.isVeg, size: 18),
                      const SizedBox(width: 8),
                      if (item.isBestSeller)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color:
                                AppColors.primaryOrange.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'BESTSELLER',
                            style: TextStyle(
                              color: AppColors.primaryOrange,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      const Spacer(),
                      RatingBadge(
                        rating: item.rating,
                        reviewCount: item.reviewCount,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(item.name,
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(
                    'From ${item.restaurantName} • ${item.prepTimeMins} mins • ${item.calories} kcal',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        Formatters.currency(item.price),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryOrange,
                        ),
                      ),
                      if (item.originalPrice != null) ...[
                        const SizedBox(width: 10),
                        Text(
                          Formatters.currency(item.originalPrice!),
                          style: const TextStyle(
                            fontSize: 15,
                            decoration: TextDecoration.lineThrough,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.description,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(height: 1.45),
                  ),

                  if (item.sizes.isNotEmpty) ...[
                    const Divider(height: 30),
                    Text('Choose Portion / Size',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 6),
                    ...item.sizes.map(
                      (size) => RadioListTile<FoodCustomizationOption>(
                        contentPadding: EdgeInsets.zero,
                        value: size,
                        groupValue: _selectedSize,
                        activeColor: AppColors.primaryOrange,
                        title: Text(size.name),
                        secondary: Text(
                          size.extraPrice == 0
                              ? 'Included'
                              : '+ ${Formatters.currency(size.extraPrice)}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        onChanged: (v) => setState(() => _selectedSize = v),
                      ),
                    ),
                  ],

                  if (item.addOns.isNotEmpty) ...[
                    const Divider(height: 28),
                    Text('Add-ons & Extras',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 6),
                    ...item.addOns.map((addOn) {
                      final checked = _selectedAddOnIds.contains(addOn.id);
                      return CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: checked,
                        activeColor: AppColors.primaryOrange,
                        title: Text(addOn.name),
                        secondary: Text(
                          '+ ${Formatters.currency(addOn.price)}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        onChanged: (val) => setState(() {
                          if (val == true) {
                            _selectedAddOnIds.add(addOn.id);
                          } else {
                            _selectedAddOnIds.remove(addOn.id);
                          }
                        }),
                      );
                    }),
                  ],

                  const Divider(height: 28),
                  Text('Special Cooking Instructions',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _noteCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Less spicy, extra crispy, no onions...',
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              top: BorderSide(color: Theme.of(context).colorScheme.outline),
            ),
          ),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border:
                      Border.all(color: Theme.of(context).colorScheme.outline),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _quantity > 1
                          ? () => setState(() => _quantity--)
                          : null,
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    Text(
                      '$_quantity',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _quantity++),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: AppButton(
                  label: item.isAvailable
                      ? 'Add to Cart • ${Formatters.currency(totalPrice)}'
                      : 'Currently Sold Out',
                  onPressed: item.isAvailable
                      ? () async {
                          final cartNotifier = ref.read(cartProvider.notifier);
                          var replace = false;
                          if (cartNotifier.hasRestaurantConflict(item)) {
                            final activeName =
                                ref.read(cartProvider).activeRestaurantName ??
                                    'another restaurant';
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Replace cart items?'),
                                content: Text(
                                  'Your cart has items from $activeName. Replace with items from ${item.restaurantName}?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('Cancel'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text('Replace'),
                                  ),
                                ],
                              ),
                            );
                            if (ok != true) return;
                            replace = true;
                          }

                          await cartNotifier.addItem(
                            foodItem: item,
                            quantity: _quantity,
                            selectedSize: _selectedSize,
                            selectedAddOns: chosenAddOns,
                            specialRequest: _noteCtrl.text.trim(),
                            replaceExistingCart: replace,
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('Added ${item.name} to your cart!'),
                            ),
                          );
                          Navigator.pop(context);
                        }
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
