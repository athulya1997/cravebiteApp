import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/food_item_model.dart';
import '../../../providers/restaurant_provider.dart';

/// Manage food items, prices, and availability.
class AdminMenuTab extends ConsumerWidget {
  const AdminMenuTab({super.key});

  void _editPriceDialog(
      BuildContext context, WidgetRef ref, FoodItemModel item) {
    final priceCtrl = TextEditingController(text: item.price.toInt().toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Update Price • ${item.name}'),
        content: TextField(
          controller: priceCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'New Price (₹)'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final parsed = double.tryParse(priceCtrl.text.trim());
              if (parsed != null && parsed > 0) {
                ref
                    .read(catalogProvider.notifier)
                    .upsertFoodItem(item.copyWith(price: parsed));
              }
              Navigator.pop(ctx);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _addDishDialog(BuildContext context, WidgetRef ref) {
    final catalog = ref.read(catalogProvider);
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '249');
    var rest = catalog.restaurants.first;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          title: const Text('Add Menu Dish'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField(
                value: rest.id,
                items: catalog.restaurants
                    .map((r) => DropdownMenuItem(value: r.id, child: Text(r.name)))
                    .toList(),
                onChanged: (id) {
                  final match = catalog.restaurants.where((r) => r.id == id);
                  if (match.isNotEmpty) setModal(() => rest = match.first);
                },
                decoration: const InputDecoration(labelText: 'Restaurant'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Dish Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price (₹)'),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final price = double.tryParse(priceCtrl.text.trim()) ?? 249;
                if (nameCtrl.text.trim().isEmpty) return;
                ref.read(catalogProvider.notifier).upsertFoodItem(
                      FoodItemModel(
                        id: 'food_${DateTime.now().millisecondsSinceEpoch}',
                        restaurantId: rest.id,
                        restaurantName: rest.name,
                        name: nameCtrl.text.trim(),
                        description: 'Chef special added via Admin Panel.',
                        category: rest.cuisines.first,
                        price: price,
                        imageUrl: rest.imageUrl,
                        isVeg: rest.isPureVeg,
                      ),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Add Dish'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(catalogProvider).foodItems;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ElevatedButton.icon(
          onPressed: () => _addDishDialog(context, ref),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add New Food Item'),
        ),
        const SizedBox(height: 14),
        ...items.map(
          (item) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(item.name,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                  '${item.restaurantName} • ${Formatters.currency(item.price)}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Edit Price',
                    icon: const Icon(Icons.edit_outlined,
                        color: AppColors.primaryOrange),
                    onPressed: () => _editPriceDialog(context, ref, item),
                  ),
                  Switch(
                    value: item.isAvailable,
                    activeColor: AppColors.vegGreen,
                    onChanged: (_) => ref
                        .read(catalogProvider.notifier)
                        .toggleFoodAvailability(item.id),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
