import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/app_button.dart';
import '../../providers/auth_provider.dart';
import '../../providers/location_provider.dart';
import '../../repositories/seed_data.dart';
import '../checkout/widgets/add_address_sheet.dart';

class ManageAddressesScreen extends ConsumerWidget {
  const ManageAddressesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user ?? SeedData.demoUser;
    final addresses = user.addresses;

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Addresses')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        itemCount: addresses.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final addr = addresses[i];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    AppColors.primaryOrange.withValues(alpha: 0.14),
                child: Icon(
                  addr.label == 'Work'
                      ? Icons.work_outline_rounded
                      : Icons.home_outlined,
                  color: AppColors.primaryOrange,
                ),
              ),
              title: Row(
                children: [
                  Text(addr.label,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (addr.isDefault) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.vegGreen.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'DEFAULT',
                        style: TextStyle(
                          color: AppColors.vegGreen,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              subtitle: Text('${addr.fullAddress}, ${addr.city} - ${addr.pincode}'),
              trailing: PopupMenuButton<String>(
                onSelected: (val) async {
                  if (val == 'default') {
                    await ref
                        .read(authProvider.notifier)
                        .setDefaultAddress(addr.id);
                    ref.read(locationProvider.notifier).selectAddress(addr);
                  } else if (val == 'delete') {
                    await ref
                        .read(authProvider.notifier)
                        .deleteAddress(addr.id);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                      value: 'default', child: Text('Set as Default')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton(
            label: 'Add New Address',
            icon: Icons.add_location_alt_outlined,
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              builder: (_) => const AddAddressSheet(),
            ),
          ),
        ),
      ),
    );
  }
}
