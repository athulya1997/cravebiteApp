import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/section_header.dart';
import '../../providers/cart_provider.dart';
import '../../providers/location_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/restaurant_provider.dart';
import 'widgets/category_strip.dart';
import 'widgets/food_item_card.dart';
import 'widgets/location_picker_sheet.dart';
import 'widgets/promo_banner_carousel.dart';
import 'widgets/restaurant_card.dart';

/// Main discovery screen with location selector, banners, categories,
/// popular restaurants, recommended dishes, best-sellers, and special offers.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = ref.watch(locationProvider).selectedAddress;
    final catalog = ref.watch(catalogProvider);
    final cartCount = ref.watch(cartProvider.select((c) => c.totalCount));

    final popularRestaurants = catalog.restaurants.take(4).toList();
    final recommended =
        catalog.foodItems.where((f) => f.isRecommended).toList();
    final bestSellers =
        catalog.foodItems.where((f) => f.isBestSeller).toList();
    final offerRestaurants =
        catalog.restaurants.where((r) => r.offerText.isNotEmpty).toList();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(catalogProvider.notifier).loadAll(),
          child: CustomScrollView(
            slivers: [
              // Sticky Location + Actions Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                            ),
                            builder: (_) => const LocationPickerSheet(),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryOrange
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.location_on_rounded,
                                  color: AppColors.primaryOrange,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          loc.label,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        const Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '${loc.fullAddress}, ${loc.city}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.notifications,
                        ),
                        icon: const Icon(Icons.notifications_none_rounded),
                        tooltip: 'Notifications',
                      ),
                      Stack(
                        children: [
                          IconButton(
                            onPressed: () =>
                                Navigator.pushNamed(context, AppRoutes.cart),
                            icon: const Icon(Icons.shopping_bag_outlined),
                            tooltip: 'Cart',
                          ),
                          if (cartCount > 0)
                            Positioned(
                              right: 6,
                              top: 6,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.secondaryRed,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '$cartCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Interactive Search Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: GestureDetector(
                    onTap: () =>
                        ref.read(bottomNavIndexProvider.notifier).state = 1,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded,
                              color: AppColors.primaryOrange),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Search for biryani, pizza, burgers...',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          const Icon(Icons.tune_rounded, size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              if (catalog.isLoading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        LoadingSkeleton(height: 160),
                        SizedBox(height: 18),
                        LoadingSkeleton(height: 90),
                        SizedBox(height: 18),
                        LoadingSkeleton(height: 220),
                      ],
                    ),
                  ),
                )
              else ...[
                // Promotional Banners
                SliverToBoxAdapter(
                  child: PromoBannerCarousel(banners: catalog.banners),
                ),

                // Food Categories
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                    child: SectionHeader(
                      title: "What's on your mind?",
                      subtitle: 'Explore curated cuisines',
                      onAction: () => Navigator.pushNamed(
                        context,
                        AppRoutes.restaurantListing,
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: CategoryStrip(
                    categories: catalog.categories,
                    onSelect: (cat) => Navigator.pushNamed(
                      context,
                      AppRoutes.restaurantListing,
                      arguments: {'category': cat.name, 'title': cat.name},
                    ),
                  ),
                ),

                // Special Offers & Discounts Strip
                if (offerRestaurants.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                      child: SectionHeader(
                        title: 'Special Offers & Deals',
                        subtitle: 'Handpicked savings near you',
                        onAction: () => Navigator.pushNamed(
                          context,
                          AppRoutes.restaurantListing,
                          arguments: {
                            'offersOnly': true,
                            'title': 'Top Offers Near You'
                          },
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 96,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: offerRestaurants.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (_, i) {
                          final r = offerRestaurants[i];
                          return GestureDetector(
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.restaurantDetails,
                              arguments: r.id,
                            ),
                            child: Container(
                              width: 240,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.primaryOrange
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.primaryOrange
                                      .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    r.offerText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.secondaryRed,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    r.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  Text(
                                    '${r.deliveryTimeMins} mins • ${r.cuisines.first}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],

                // Recommended Dishes Horizontal
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
                    child: SectionHeader(
                      title: 'Recommended Dishes',
                      subtitle: 'Chef favorites picked for you',
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 234,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: recommended.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final item = recommended[i];
                        return FoodItemCard(
                          item: item,
                          horizontal: true,
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.foodDetails,
                            arguments: item.id,
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Popular Restaurants
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
                    child: SectionHeader(
                      title: 'Popular Restaurants',
                      subtitle: 'Top rated kitchens delivering now',
                      onAction: () => Navigator.pushNamed(
                        context,
                        AppRoutes.restaurantListing,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.separated(
                    itemCount: popularRestaurants.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (_, i) {
                      final r = popularRestaurants[i];
                      return RestaurantCard(
                        restaurant: r,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.restaurantDetails,
                          arguments: r.id,
                        ),
                      );
                    },
                  ),
                ),

                // Best-Selling Food Items
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                    child: SectionHeader(
                      title: 'Best-Selling Items',
                      subtitle: 'Most reordered dishes this week',
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  sliver: SliverList.separated(
                    itemCount: bestSellers.take(5).length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final item = bestSellers[i];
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
            ],
          ),
        ),
      ),
    );
  }
}
