import 'package:flutter/foundation.dart';
import '../core/constants/app_constants.dart';
import '../core/services/firebase_service.dart';
import '../core/services/storage_service.dart';
import '../models/order_model.dart';
import '../models/payment_record_model.dart';
import 'seed_data.dart';

/// Persists and syncs customer orders & payment records.
class OrderRepository {
  Future<List<OrderModel>> fetchOrders(String userId) async {
    final db = FirebaseService.firestore;
    if (db != null) {
      try {
        final snap = await db
            .collection(AppConstants.colOrders)
            .where('userId', isEqualTo: userId)
            .get();
        if (snap.docs.isNotEmpty) {
          final list = snap.docs.map((d) => OrderModel.fromJson(d.data())).toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        }
      } catch (e) {
        debugPrint('Firestore fetchOrders fallback: $e');
      }
    }

    final saved = StorageService.getJsonList(AppConstants.keyOrdersJson);
    if (saved == null) {
      final seeded = SeedData.initialOrders();
      await saveOrdersLocally(seeded);
      return seeded;
    }
    final list = saved.map(OrderModel.fromJson).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> saveOrdersLocally(List<OrderModel> orders) async {
    await StorageService.setJsonList(
      AppConstants.keyOrdersJson,
      orders.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> saveOrder(OrderModel order, PaymentRecordModel? payment) async {
    final db = FirebaseService.firestore;
    if (db != null) {
      try {
        await db.collection(AppConstants.colOrders).doc(order.id).set(order.toJson());
        if (payment != null) {
          await db
              .collection(AppConstants.colPayments)
              .doc(payment.id)
              .set(payment.toJson());
        }
      } catch (e) {
        debugPrint('Firestore saveOrder skipped: $e');
      }
    }
  }
}
