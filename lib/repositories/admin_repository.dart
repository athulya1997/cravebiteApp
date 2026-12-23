import '../models/delivery_partner_model.dart';
import '../models/user_model.dart';
import 'seed_data.dart';

/// Admin data access for customers and delivery partners.
class AdminRepository {
  List<DeliveryPartnerModel> fetchDeliveryPartners() {
    return List<DeliveryPartnerModel>.from(SeedData.deliveryPartners);
  }

  List<UserModel> fetchCustomers() {
    return [
      SeedData.demoUser,
      UserModel(
        id: 'cust_2',
        name: 'Sneha Kapoor',
        email: 'sneha.kapoor@example.com',
        phone: '+91 98450 11223',
        referralCode: 'SNEHA50',
        rewardPoints: 410,
        createdAt: DateTime.now().subtract(const Duration(days: 45)),
      ),
      UserModel(
        id: 'cust_3',
        name: 'Rohan Malhotra',
        email: 'rohan.m@example.com',
        phone: '+91 99001 77889',
        referralCode: 'ROHAN50',
        rewardPoints: 95,
        createdAt: DateTime.now().subtract(const Duration(days: 19)),
      ),
      UserModel(
        id: 'cust_4',
        name: 'Ananya Rao',
        email: 'ananya.rao@example.com',
        phone: '+91 97412 66554',
        referralCode: 'ANANYA50',
        rewardPoints: 320,
        createdAt: DateTime.now().subtract(const Duration(days: 8)),
      ),
    ];
  }
}
