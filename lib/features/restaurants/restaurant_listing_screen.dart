import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/routes/app_router.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../providers/restaurant_provider.dart';
import '../home/widgets/restaurant_card.dart';

/// Filterable & sortable list of restaurants.
class RestaurantListingScreen extends ConsumerStatefulWidget {
  final String? categoryFilter;
  final bool offersOnly;
  final String title;

  const RestaurantListingScreen({
    super.key,
    this.categoryFilter,
    this.offersOnly = false,
    this.title = 'All Restaurants',
  });

  @override
  ConsumerState<RestaurantListingScreen> createState() =>
      _RestaurantListingScreenState();
}

class _RestaurantListingScreenState
    extends ConsumerState<RestaurantListingScreen> {
  bool _vegOnly = false;
  bool _openOnly = false;
  String _sortBy = 'Rating';

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    var list = catalog.restaurants.where((r) {
      if (widget.categoryFilter != null &&
          !r.cuisines.any((c) =>
              c.toLowerCase() == widget.categoryFilter!.toLowerCase())) {
        return false;
      }
      if (widget.offersOnly && r.offerText.isEmpty) return false;
      if (_vegOnly && !r.isPureVeg) return false;
      if (_openOnly && !r.isOpen) return false;
      return true;
    }).toList();

    if (_sortBy == 'Rating') {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (_sortBy == 'Delivery Time') {
      list.sort((a, b) => a.deliveryTimeMins.compareTo(b.deliveryTimeMins));
    } else if (_sortBy == 'Cost: Low to High') {
      list.sort((a, b) => a.costForTwo.compareTo(b.costForTwo));
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          SizedBox(
            height: 46,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: [
                FilterChip(
                  label: const Text('Pure Veg'),
                  selected: _vegOnly,
                  onSelected: (v) => setState(() => _vegOnly = v),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Open Now'),
                  selected: _openOnly,
                  onSelected: (v) => setState(() => _openOnly = v),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  onSelected: (v) => setState(() => _sortBy = v),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'Rating', child: Text('Top Rated')),
                    PopupMenuItem(
                        value: 'Delivery Time', child: Text('Fastest Delivery')),
                    PopupMenuItem(
                        value: 'Cost: Low to High',
                        child: Text('Cost: Low to High')),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.sort_rounded, size: 16),
                    label: Text('Sort: $_sortBy'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.storefront_outlined,
                    title: 'No matching restaurants',
                    subtitle: 'Try removing some filters to see more kitchens.',
                    actionLabel: 'Reset Filters',
                    onAction: () => setState(() {
                      _vegOnly = false;
                      _openOnly = false;
                    }),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (_, i) {
                      final r = list[i];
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
        ],
      ),
    );
  }
}
