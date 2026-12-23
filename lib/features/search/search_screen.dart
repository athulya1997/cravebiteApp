import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../providers/restaurant_provider.dart';
import '../home/widgets/food_item_card.dart';
import '../home/widgets/restaurant_card.dart';

enum SearchSortOption { relevance, rating, deliveryTime, priceLow }

/// Search restaurants and dishes with suggestions, recent searches, filters, and sorting.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _selectedCuisine;
  bool _vegOnly = false;
  bool _offersOnly = false;
  SearchSortOption _sort = SearchSortOption.relevance;

  static const _suggestions = [
    'Chicken Biryani',
    'Margherita Pizza',
    'Truffle Burger',
    'Masala Dosa',
    'Noodles',
    'Chocolate Cake',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _applySearch(String term) {
    setState(() {
      _query = term;
      _searchCtrl.text = term;
    });
    if (term.trim().isNotEmpty) {
      ref.read(catalogProvider.notifier).addSearchTerm(term);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    final q = _query.trim().toLowerCase();

    var filteredRestaurants = catalog.restaurants.where((r) {
      if (_vegOnly && !r.isPureVeg) return false;
      if (_offersOnly && r.offerText.isEmpty) return false;
      if (_selectedCuisine != null &&
          !r.cuisines.any(
              (c) => c.toLowerCase() == _selectedCuisine!.toLowerCase())) {
        return false;
      }
      if (q.isEmpty) return true;
      return r.name.toLowerCase().contains(q) ||
          r.cuisines.any((c) => c.toLowerCase().contains(q));
    }).toList();

    var filteredFoods = catalog.foodItems.where((f) {
      if (_vegOnly && !f.isVeg) return false;
      if (_selectedCuisine != null &&
          f.category.toLowerCase() != _selectedCuisine!.toLowerCase()) {
        return false;
      }
      if (q.isEmpty) return true;
      return f.name.toLowerCase().contains(q) ||
          f.category.toLowerCase().contains(q) ||
          f.restaurantName.toLowerCase().contains(q);
    }).toList();

    switch (_sort) {
      case SearchSortOption.rating:
        filteredRestaurants.sort((a, b) => b.rating.compareTo(a.rating));
        filteredFoods.sort((a, b) => b.rating.compareTo(a.rating));
      case SearchSortOption.deliveryTime:
        filteredRestaurants
            .sort((a, b) => a.deliveryTimeMins.compareTo(b.deliveryTimeMins));
      case SearchSortOption.priceLow:
        filteredFoods.sort((a, b) => a.price.compareTo(b.price));
      case SearchSortOption.relevance:
        break;
    }

    final showDiscovery =
        q.isEmpty && _selectedCuisine == null && !_vegOnly && !_offersOnly;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              onSubmitted: _applySearch,
              decoration: InputDecoration(
                hintText: 'Search restaurants, dishes, cuisines...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => _applySearch(''),
                      )
                    : null,
              ),
            ),
          ),

          // Filter & Sort Chips Bar
          SizedBox(
            height: 44,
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
                  label: const Text('Great Offers'),
                  selected: _offersOnly,
                  onSelected: (v) => setState(() => _offersOnly = v),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<SearchSortOption>(
                  onSelected: (v) => setState(() => _sort = v),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: SearchSortOption.relevance,
                      child: Text('Sort: Relevance'),
                    ),
                    PopupMenuItem(
                      value: SearchSortOption.rating,
                      child: Text('Sort: Rating High-Low'),
                    ),
                    PopupMenuItem(
                      value: SearchSortOption.deliveryTime,
                      child: Text('Sort: Fastest Delivery'),
                    ),
                    PopupMenuItem(
                      value: SearchSortOption.priceLow,
                      child: Text('Sort: Price Low-High'),
                    ),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.sort_rounded, size: 16),
                    label: Text(
                      switch (_sort) {
                        SearchSortOption.relevance => 'Sort',
                        SearchSortOption.rating => 'Top Rated',
                        SearchSortOption.deliveryTime => 'Fastest',
                        SearchSortOption.priceLow => 'Price: Low',
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ...catalog.categories.map((c) {
                  final selected = _selectedCuisine == c.name;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('${c.emoji} ${c.name}'),
                      selected: selected,
                      onSelected: (_) => setState(() {
                        _selectedCuisine = selected ? null : c.name;
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: showDiscovery
                ? ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (catalog.recentSearches.isNotEmpty) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Recent Searches',
                                style: Theme.of(context).textTheme.titleMedium),
                            TextButton(
                              onPressed: () => ref
                                  .read(catalogProvider.notifier)
                                  .clearRecentSearches(),
                              child: const Text('Clear'),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: catalog.recentSearches
                              .map(
                                (term) => ActionChip(
                                  avatar: const Icon(Icons.history_rounded,
                                      size: 16),
                                  label: Text(term),
                                  onPressed: () => _applySearch(term),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 22),
                      ],
                      Text('Popular Suggestions',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _suggestions
                            .map(
                              (s) => ActionChip(
                                avatar: const Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 16,
                                    color: AppColors.primaryOrange),
                                label: Text(s),
                                onPressed: () => _applySearch(s),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 24),
                      Text('Browse by Cuisine',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 2.6,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                        ),
                        itemCount: catalog.categories.length,
                        itemBuilder: (_, i) {
                          final cat = catalog.categories[i];
                          return InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () =>
                                setState(() => _selectedCuisine = cat.name),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.outline,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Text(cat.emoji,
                                      style: const TextStyle(fontSize: 22)),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      cat.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  )
                : (filteredRestaurants.isEmpty && filteredFoods.isEmpty)
                    ? EmptyStateWidget(
                        icon: Icons.search_off_rounded,
                        title: 'No results found',
                        subtitle:
                            'Try another dish name, cuisine, or clear your active filters.',
                        actionLabel: 'Reset Filters',
                        onAction: () => setState(() {
                          _query = '';
                          _searchCtrl.clear();
                          _selectedCuisine = null;
                          _vegOnly = false;
                          _offersOnly = false;
                        }),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                        children: [
                          if (filteredRestaurants.isNotEmpty) ...[
                            Text(
                              'Restaurants (${filteredRestaurants.length})',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 10),
                            ...filteredRestaurants.map(
                              (r) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: RestaurantCard(
                                  restaurant: r,
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.restaurantDetails,
                                    arguments: r.id,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          if (filteredFoods.isNotEmpty) ...[
                            Text(
                              'Dishes (${filteredFoods.length})',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 10),
                            ...filteredFoods.map(
                              (f) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: FoodItemCard(
                                  item: f,
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.foodDetails,
                                    arguments: f.id,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}
