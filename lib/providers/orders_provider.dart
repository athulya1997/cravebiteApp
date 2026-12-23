import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/notification_service.dart';
import '../models/address_model.dart';
import '../models/cart_item_model.dart';
import '../models/delivery_partner_model.dart';
import '../models/order_model.dart';
import '../models/payment_record_model.dart';
import '../repositories/order_repository.dart';
import '../repositories/seed_data.dart';
import 'auth_provider.dart';
import 'restaurant_provider.dart';

final orderRepositoryProvider =
    Provider<OrderRepository>((ref) => OrderRepository());

final ordersProvider = StateNotifierProvider<OrdersNotifier, List<OrderModel>>(
  (ref) => OrdersNotifier(ref.read(orderRepositoryProvider), ref)..loadOrders(),
);

/// Manages active and past orders, order placement, cancellation, and live progression.
class OrdersNotifier extends StateNotifier<List<OrderModel>> {
  final OrderRepository _repo;
  final Ref _ref;
  Timer? _simulationTimer;

  OrdersNotifier(this._repo, this._ref) : super(const []);

  Future<void> loadOrders() async {
    final userId = _ref.read(authProvider).user?.id ?? SeedData.demoUser.id;
    final list = await _repo.fetchOrders(userId);
    state = list;
  }

  Future<OrderModel> placeOrder({
    required List<CartItemModel> items,
    required double subtotal,
    required double discount,
    required double deliveryFee,
    required double tax,
    required double packagingFee,
    required double grandTotal,
    required AddressModel deliveryAddress,
    required String deliveryInstructions,
    required String contactPhone,
    required String paymentMethod,
    required String transactionId,
    String? couponCode,
  }) async {
    final user = _ref.read(authProvider).user ?? SeedData.demoUser;
    final firstItem = items.first;
    final restaurants = _ref.read(catalogProvider).restaurants;
    final rest = restaurants.where((r) => r.id == firstItem.foodItem.restaurantId);
    final restaurant = rest.isNotEmpty ? rest.first : restaurants.first;
    final partner = SeedData.deliveryPartners.first;

    final orderId = 'CB-${1000 + (DateTime.now().millisecondsSinceEpoch % 8999)}';
    final order = OrderModel(
      id: orderId,
      userId: user.id,
      customerName: user.name,
      restaurantId: restaurant.id,
      restaurantName: restaurant.name,
      restaurantImage: restaurant.imageUrl,
      restaurantLat: restaurant.latitude,
      restaurantLng: restaurant.longitude,
      items: items,
      subtotal: subtotal,
      discount: discount,
      deliveryFee: deliveryFee,
      tax: tax,
      packagingFee: packagingFee,
      grandTotal: grandTotal,
      status: OrderStatus.confirmed,
      deliveryAddress: deliveryAddress,
      deliveryInstructions: deliveryInstructions,
      contactPhone: contactPhone,
      paymentMethod: paymentMethod,
      paymentStatus: paymentMethod == 'Cash on Delivery' ? 'Pending (COD)' : 'Paid',
      couponCode: couponCode,
      deliveryPartner: partner,
      createdAt: DateTime.now(),
      estimatedMinutes: restaurant.deliveryTimeMins,
    );

    final payment = PaymentRecordModel(
      id: 'pay_${DateTime.now().millisecondsSinceEpoch}',
      orderId: orderId,
      userId: user.id,
      method: paymentMethod,
      transactionId: transactionId,
      amount: grandTotal,
      status: paymentMethod == 'Cash on Delivery' ? 'Pending' : 'Success',
      createdAt: DateTime.now(),
    );

    final updated = [order, ...state];
    state = updated;
    await _repo.saveOrdersLocally(updated);
    await _repo.saveOrder(order, payment);

    // Reward 20 points per order
    await _ref.read(authProvider.notifier).addRewardPoints(20);
    NotificationService.pushLocalNotification(
      title: 'Order $orderId Confirmed!',
      body: '${restaurant.name} received your order. Estimated delivery in ${restaurant.deliveryTimeMins} mins.',
      type: 'order',
    );

    _startStatusSimulation(orderId);
    return order;
  }

  void _startStatusSimulation(String orderId) {
    _simulationTimer?.cancel();
    _simulationTimer = Timer.periodic(const Duration(seconds: 12), (timer) {
      final idx = state.indexWhere((o) => o.id == orderId);
      if (idx < 0) {
        timer.cancel();
        return;
      }
      final current = state[idx];
      if (!current.status.isActive) {
        timer.cancel();
        return;
      }
      final next = switch (current.status) {
        OrderStatus.confirmed => OrderStatus.preparing,
        OrderStatus.preparing => OrderStatus.pickedUp,
        OrderStatus.pickedUp => OrderStatus.onTheWay,
        OrderStatus.onTheWay => OrderStatus.delivered,
        _ => current.status,
      };
      if (next != current.status) {
        updateOrderStatus(orderId, next);
      }
    });
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    final updated = state.map((o) {
      if (o.id != orderId) return o;
      final remainingMins = switch (status) {
        OrderStatus.confirmed => o.estimatedMinutes,
        OrderStatus.preparing => (o.estimatedMinutes - 6).clamp(8, 60),
        OrderStatus.pickedUp => (o.estimatedMinutes - 14).clamp(5, 60),
        OrderStatus.onTheWay => 6,
        OrderStatus.delivered => 0,
        OrderStatus.cancelled => 0,
      };
      return o.copyWith(status: status, estimatedMinutes: remainingMins);
    }).toList();
    state = updated;
    await _repo.saveOrdersLocally(updated);

    NotificationService.pushLocalNotification(
      title: 'Order $orderId: ${status.label}',
      body: 'Your order status updated to ${status.label}.',
      type: 'order',
    );
  }

  Future<void> assignDeliveryPartner(
    String orderId,
    DeliveryPartnerModel partner,
  ) async {
    final updated = state
        .map((o) => o.id == orderId ? o.copyWith(deliveryPartner: partner) : o)
        .toList();
    state = updated;
    await _repo.saveOrdersLocally(updated);
  }

  Future<void> cancelOrder(String orderId) async {
    await updateOrderStatus(orderId, OrderStatus.cancelled);
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }
}
