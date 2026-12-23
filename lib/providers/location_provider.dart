import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/location_service.dart';
import '../models/address_model.dart';
import '../repositories/seed_data.dart';
import 'auth_provider.dart';

class DeliveryLocationState {
  final AddressModel selectedAddress;
  final bool isDetecting;

  const DeliveryLocationState({
    required this.selectedAddress,
    this.isDetecting = false,
  });

  DeliveryLocationState copyWith({
    AddressModel? selectedAddress,
    bool? isDetecting,
  }) {
    return DeliveryLocationState(
      selectedAddress: selectedAddress ?? this.selectedAddress,
      isDetecting: isDetecting ?? this.isDetecting,
    );
  }
}

final locationProvider =
    StateNotifierProvider<LocationNotifier, DeliveryLocationState>((ref) {
  final user = ref.watch(authProvider).user;
  final initial = (user != null && user.addresses.isNotEmpty)
      ? user.addresses.firstWhere(
          (a) => a.isDefault,
          orElse: () => user.addresses.first,
        )
      : SeedData.demoUser.addresses.first;
  return LocationNotifier(initial);
});

/// Tracks active delivery address and live GPS detection.
class LocationNotifier extends StateNotifier<DeliveryLocationState> {
  LocationNotifier(AddressModel initial)
      : super(DeliveryLocationState(selectedAddress: initial));

  void selectAddress(AddressModel address) {
    state = state.copyWith(selectedAddress: address);
  }

  Future<void> detectGpsLocation() async {
    state = state.copyWith(isDetecting: true);
    final resolved = await LocationService.detectCurrentLocation();
    state = state.copyWith(
      isDetecting: false,
      selectedAddress: AddressModel(
        id: 'addr_gps',
        label: resolved.isLiveGps ? 'Current GPS' : 'Detected Area',
        fullAddress: resolved.areaName,
        city: resolved.city,
        pincode: '560038',
        latitude: resolved.latitude,
        longitude: resolved.longitude,
        isDefault: true,
      ),
    );
  }
}
