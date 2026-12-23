import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/delivery_partner_model.dart';
import '../../../providers/admin_provider.dart';

/// Manage customers and delivery partners.
class AdminPeopleTab extends ConsumerWidget {
  const AdminPeopleTab({super.key});

  void _addRiderDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: '+91 98444 55667');
    final vehicleCtrl = TextEditingController(text: 'KA-02-XY-7712');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Delivery Partner'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Rider Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(labelText: 'Phone Number'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: vehicleCtrl,
              decoration: const InputDecoration(labelText: 'Vehicle Number'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              ref.read(deliveryPartnersProvider.notifier).addPartner(
                    DeliveryPartnerModel(
                      id: 'dp_${DateTime.now().millisecondsSinceEpoch}',
                      name: nameCtrl.text.trim(),
                      phone: phoneCtrl.text.trim(),
                      vehicleNumber: vehicleCtrl.text.trim(),
                    ),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Add Rider'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partners = ref.watch(deliveryPartnersProvider);
    final customers = ref.watch(adminCustomersProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Delivery Partners (${partners.length})',
                style: Theme.of(context).textTheme.titleMedium),
            TextButton.icon(
              onPressed: () => _addRiderDialog(context, ref),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Rider'),
            ),
          ],
        ),
        ...partners.map(
          (p) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: SwitchListTile(
              title: Text('${p.name} (★ ${p.rating})',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${p.vehicleNumber} • ${p.phone}'),
              value: p.isAvailable,
              activeColor: AppColors.vegGreen,
              onChanged: (_) => ref
                  .read(deliveryPartnersProvider.notifier)
                  .toggleAvailability(p.id),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text('Customers (${customers.length})',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ...customers.map(
          (c) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    AppColors.primaryOrange.withValues(alpha: 0.14),
                child: Text(
                  c.name[0],
                  style: const TextStyle(
                      color: AppColors.primaryOrange,
                      fontWeight: FontWeight.w800),
                ),
              ),
              title: Text(c.name,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${c.email} • ${c.phone}'),
              trailing: Chip(label: Text('${c.rewardPoints} pts')),
            ),
          ),
        ),
      ],
    );
  }
}
