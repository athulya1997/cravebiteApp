import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/restaurant_provider.dart';
import '../home/widgets/food_item_card.dart';
import '../home/widgets/restaurant_card.dart';

/// Favorites tab displaying wishlisted restaurants and food items.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fav = ref.watch(favoritesProvider);
    final catalog = ref.watch(catalogProvider);

    final favRestaurants = catalog.restaurants
        .where((r) => fav.restaurantIds.contains(r.id))
        .toList();
    final favFoods = catalog.foodItems
        .where((f) => fav.foodIds.contains(f.id))
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Favorites'),
          automaticallyImplyLeading: false,
          bottom: const TabBar(
            indicatorColor: AppColors.primaryOrange,
            labelColor: AppColors.primaryOrange,
            tabs: [
              Tab(text: 'Restaurants'),
              Tab(text: 'Dishes'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            favRestaurants.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.favorite_border_rounded,
                    title: 'No favorite restaurants yet',
                    subtitle:
                        'Tap the heart icon on any restaurant to bookmark it here.',
                    actionLabel: 'Explore Kitchens',
                    onAction: () =>
                        ref.read(bottomNavIndexProvider.notifier).state = 0,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    itemCount: favRestaurants.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (_, i) {
                      final r = favRestaurants[i];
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
            favFoods.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.fastfood_outlined,
                    title: 'No favorite dishes yet',
                    subtitle:
                        'Save dishes you love so you can reorder them in one tap.',
                    actionLabel: 'Browse Dishes',
                    onAction: () =>
                        ref.read(bottomNavIndexProvider.notifier).state = 0,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    itemCount: favFoods.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final f = favFoods[i];
                      return FoodItemCard(
                        item: f,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.foodDetails,
                          arguments: f.id,
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
