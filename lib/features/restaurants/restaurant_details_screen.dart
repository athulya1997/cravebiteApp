import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/food_image.dart';
import '../../core/widgets/rating_badge.dart';
import '../../models/review_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/restaurant_provider.dart';
import '../home/widgets/food_item_card.dart';

/// Storefront details with menu categories, veg/non-veg filters, and reviews.
class RestaurantDetailsScreen extends ConsumerStatefulWidget {
  final String restaurantId;

  const RestaurantDetailsScreen({super.key, required this.restaurantId});

  @override
  ConsumerState<RestaurantDetailsScreen> createState() =>
      _RestaurantDetailsScreenState();
}

class _RestaurantDetailsScreenState
    extends ConsumerState<RestaurantDetailsScreen> {
  String _selectedCategory = 'All';
  String _dietFilter = 'All'; // All, Veg, Non-Veg

  void _openReviewsSheet(String restaurantId, String restaurantName) {
    final reviewCtrl = TextEditingController();
    double rating = 5;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final reviews = ref
              .watch(catalogProvider)
              .reviews
              .where((r) => r.restaurantId == restaurantId)
              .toList();
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              MediaQuery.viewInsetsOf(ctx).bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$restaurantName Reviews',
                    style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 12),
                if (reviews.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('No reviews yet. Be the first to review!'),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: reviews.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (_, i) {
                        final r = reviews[i];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(r.userName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                              ),
                              RatingBadge(rating: r.rating, compact: true),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(r.comment),
                          ),
                        );
                      },
                    ),
                  ),
                const Divider(height: 24),
                Text('Write a Review',
                    style: Theme.of(ctx).textTheme.titleSmall),
                Row(
                  children: List.generate(5, (i) {
                    final star = i + 1;
                    return IconButton(
                      onPressed: () =>
                          setModalState(() => rating = star.toDouble()),
                      icon: Icon(
                        star <= rating
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: AppColors.ratingAmber,
                      ),
                    );
                  }),
                ),
                TextField(
                  controller: reviewCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Share your experience...',
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (reviewCtrl.text.trim().isEmpty) return;
                      final user = ref.read(authProvider).user;
                      ref.read(catalogProvider.notifier).addReview(
                            ReviewModel(
                              id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
                              restaurantId: restaurantId,
                              userId: user?.id ?? 'guest',
                              userName: user?.name ?? 'Foodie',
                              rating: rating,
                              comment: reviewCtrl.text.trim(),
                              createdAt: DateTime.now(),
                            ),
                          );
                      reviewCtrl.clear();
                    },
                    child: const Text('Post Review'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    final restaurant = catalog.restaurants.firstWhere(
      (r) => r.id == widget.restaurantId,
      orElse: () => catalog.restaurants.first,
    );
    final allItems = catalog.foodItems
        .where((f) => f.restaurantId == restaurant.id)
        .toList();
    final menuCategories = ['All', ...{for (final f in allItems) f.category}];

    final filteredItems = allItems.where((f) {
      if (_selectedCategory != 'All' && f.category != _selectedCategory) {
        return false;
      }
      if (_dietFilter == 'Veg' && !f.isVeg) return false;
      if (_dietFilter == 'Non-Veg' && f.isVeg) return false;
      return true;
    }).toList();

    final isFav =
        ref.watch(favoritesProvider).restaurantIds.contains(restaurant.id);
    final cart = ref.watch(cartProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  FoodImage(
                    imageUrl: restaurant.bannerUrl,
                    borderRadius: BorderRadius.zero,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.3),
                          Colors.black.withValues(alpha: 0.65),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => ref
                    .read(favoritesProvider.notifier)
                    .toggleRestaurant(restaurant.id),
                icon: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav ? AppColors.secondaryRed : Colors.white,
                ),
              ),
            ],
          ),

          // Restaurant Info Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              restaurant.name,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _openReviewsSheet(
                                restaurant.id, restaurant.name),
                            child: RatingBadge(
                              rating: restaurant.rating,
                              reviewCount: restaurant.reviewCount,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        restaurant.cuisines.join(' • '),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${restaurant.address} • ${restaurant.distanceKm} km away',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        restaurant.description,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const Divider(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _InfoTag(
                            icon: Icons.access_time_filled_rounded,
                            label:
                                Formatters.etaRange(restaurant.deliveryTimeMins),
                          ),
                          _InfoTag(
                            icon: Icons.delivery_dining_rounded,
                            label: restaurant.deliveryFee == 0
                                ? 'Free Delivery'
                                : '${Formatters.currency(restaurant.deliveryFee)} Fee',
                          ),
                          _InfoTag(
                            icon: restaurant.isOpen
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            label: restaurant.isOpen ? 'Open Now' : 'Closed',
                            color: restaurant.isOpen
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ],
                      ),
                      if (restaurant.offerText.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color:
                                AppColors.primaryOrange.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.local_offer_rounded,
                                  size: 16, color: AppColors.primaryOrange),
                              const SizedBox(width: 8),
                              Text(
                                restaurant.offerText,
                                style: const TextStyle(
                                  color: AppColors.primaryOrangeDark,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Veg/Non-Veg + Menu Category Filters
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text('Menu',
                          style: Theme.of(context).textTheme.titleLarge),
                      const Spacer(),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'All', label: Text('All')),
                          ButtonSegment(value: 'Veg', label: Text('Veg')),
                          ButtonSegment(
                              value: 'Non-Veg', label: Text('Non-Veg')),
                        ],
                        selected: {_dietFilter},
                        onSelectionChanged: (s) =>
                            setState(() => _dietFilter = s.first),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: menuCategories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final cat = menuCategories[i];
                      return ChoiceChip(
                        label: Text(cat),
                        selected: _selectedCategory == cat,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),

          // Menu Items
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: SliverList.separated(
              itemCount: filteredItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final item = filteredItems[i];
                return FoodItemCard(
                  item: item,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.foodDetails,
                    arguments: item.id,
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: cart.totalCount > 0
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, AppRoutes.cart),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Text(
                          '${cart.totalCount} item${cart.totalCount > 1 ? 's' : ''} • ${Formatters.currency(cart.subtotal)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          'View Cart',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.shopping_bag_rounded,
                            color: Colors.white, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class _InfoTag extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const _InfoTag({
    required this.icon,
    required this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color ?? AppColors.primaryOrange),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
