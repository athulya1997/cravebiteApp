import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/delivery_partner_model.dart';
import '../models/user_model.dart';
import '../repositories/admin_repository.dart';

final adminRepositoryProvider =
    Provider<AdminRepository>((ref) => AdminRepository());

final deliveryPartnersProvider =
    StateNotifierProvider<DeliveryPartnersNotifier, List<DeliveryPartnerModel>>(
  (ref) => DeliveryPartnersNotifier(ref.read(adminRepositoryProvider)),
);

class DeliveryPartnersNotifier extends StateNotifier<List<DeliveryPartnerModel>> {
  DeliveryPartnersNotifier(AdminRepository repo)
      : super(repo.fetchDeliveryPartners());

  void toggleAvailability(String id) {
    state = state
        .map((p) => p.id == id ? p.copyWith(isAvailable: !p.isAvailable) : p)
        .toList();
  }

  void addPartner(DeliveryPartnerModel partner) {
    state = [partner, ...state];
  }
}

final adminCustomersProvider = Provider<List<UserModel>>((ref) {
  return ref.read(adminRepositoryProvider).fetchCustomers();
});
