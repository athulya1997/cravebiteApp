import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/category_model.dart';
import '../../../models/restaurant_model.dart';
import '../../../providers/restaurant_provider.dart';

/// Manage restaurants and food categories from the Admin Panel.
class AdminRestaurantsTab extends ConsumerWidget {
  const AdminRestaurantsTab({super.key});

  void _showAddRestaurantDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final cuisineCtrl = TextEditingController(text: 'North Indian');
    final addressCtrl = TextEditingController(text: 'Indiranagar');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Restaurant'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Restaurant Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: cuisineCtrl,
              decoration: const InputDecoration(labelText: 'Primary Cuisine'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: addressCtrl,
              decoration: const InputDecoration(labelText: 'Address'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              ref.read(catalogProvider.notifier).upsertRestaurant(
                    RestaurantModel(
                      id: 'rest_${DateTime.now().millisecondsSinceEpoch}',
                      name: nameCtrl.text.trim(),
                      description: 'Partner kitchen added via Admin Dashboard.',
                      imageUrl:
                          'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80',
                      bannerUrl:
                          'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=1000&q=80',
                      cuisines: [cuisineCtrl.text.trim()],
                      rating: 4.5,
                      reviewCount: 25,
                      deliveryTimeMins: 26,
                      deliveryFee: 25,
                      distanceKm: 1.5,
                      address: addressCtrl.text.trim(),
                      latitude: 12.9716,
                      longitude: 77.5946,
                      offerText: '20% OFF',
                    ),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddCategoryDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final emojiCtrl = TextEditingController(text: '🌮');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Food Category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Category Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: emojiCtrl,
              decoration: const InputDecoration(labelText: 'Emoji'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              ref.read(catalogProvider.notifier).addCategory(
                    CategoryModel(
                      id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
                      name: nameCtrl.text.trim(),
                      emoji: emojiCtrl.text.trim().isEmpty
                          ? '🍽️'
                          : emojiCtrl.text.trim(),
                      imageUrl:
                          'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400&q=80',
                    ),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _showAddRestaurantDialog(context, ref),
                icon: const Icon(Icons.add_business_rounded, size: 18),
                label: const Text('Add Restaurant'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showAddCategoryDialog(context, ref),
                icon: const Icon(Icons.category_outlined, size: 18),
                label: const Text('Add Category'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Categories (${catalog.categories.length})',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: catalog.categories
              .map((c) => Chip(label: Text('${c.emoji} ${c.name}')))
              .toList(),
        ),
        const SizedBox(height: 18),
        Text('Restaurants (${catalog.restaurants.length})',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ...catalog.restaurants.map(
          (r) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: SwitchListTile(
              title: Text(r.name,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${r.cuisines.join(', ')} • ★ ${r.rating}'),
              value: r.isOpen,
              activeColor: AppColors.vegGreen,
              onChanged: (_) => ref
                  .read(catalogProvider.notifier)
                  .toggleRestaurantOpen(r.id),
            ),
          ),
        ),
      ],
    );
  }
}
