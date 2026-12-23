import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_router.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/location_provider.dart';
import '../../../repositories/seed_data.dart';

/// Bottom sheet allowing the user to detect GPS location or pick a saved address.
class LocationPickerSheet extends ConsumerWidget {
  const LocationPickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locState = ref.watch(locationProvider);
    final user = ref.watch(authProvider).user;
    final addresses = user?.addresses ?? SeedData.demoUser.addresses;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Select Delivery Location',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: AppColors.primaryOrange.withValues(alpha: 0.4),
              ),
            ),
            leading: locState.isDetecting
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  )
                : const Icon(Icons.my_location_rounded,
                    color: AppColors.primaryOrange),
            title: const Text('Use current location',
                style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('Enable GPS for accurate doorstep delivery'),
            onTap: () async {
              await ref.read(locationProvider.notifier).detectGpsLocation();
              if (context.mounted) Navigator.pop(context);
            },
          ),
          const SizedBox(height: 18),
          Text('Saved Addresses',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          ...addresses.map((addr) {
            final selected = locState.selectedAddress.id == addr.id;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: selected
                    ? AppColors.primaryOrange
                    : AppColors.primaryOrange.withValues(alpha: 0.12),
                child: Icon(
                  addr.label == 'Work'
                      ? Icons.work_outline_rounded
                      : Icons.home_outlined,
                  color: selected ? Colors.white : AppColors.primaryOrange,
                ),
              ),
              title: Text(addr.label,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${addr.fullAddress}, ${addr.city}'),
              trailing: selected
                  ? const Icon(Icons.check_circle_rounded,
                      color: AppColors.primaryOrange)
                  : null,
              onTap: () {
                ref.read(locationProvider.notifier).selectAddress(addr);
                Navigator.pop(context);
              },
            );
          }),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.manageAddresses);
            },
            icon: const Icon(Icons.add_location_alt_outlined),
            label: const Text('Manage or Add New Address'),
          ),
        ],
      ),
    );
  }
}
