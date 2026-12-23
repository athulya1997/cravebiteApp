import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../models/cart_item_model.dart';
import '../models/coupon_model.dart';
import '../models/food_item_model.dart';
import '../repositories/user_repository.dart';
import 'restaurant_provider.dart';

class CartState {
  final List<CartItemModel> items;
  final CouponModel? appliedCoupon;
  final double restaurantDeliveryFee;

  const CartState({
    this.items = const [],
    this.appliedCoupon,
    this.restaurantDeliveryFee = 29,
  });

  int get totalCount => items.fold(0, (sum, item) => sum + item.quantity);

  String? get activeRestaurantId =>
      items.isEmpty ? null : items.first.foodItem.restaurantId;

  String? get activeRestaurantName =>
      items.isEmpty ? null : items.first.foodItem.restaurantName;

  double get subtotal => items.fold(0, (sum, item) => sum + item.totalPrice);

  double get deliveryFee {
    if (items.isEmpty) return 0;
    if (subtotal >= AppConstants.freeDeliveryThreshold) return 0;
    if (appliedCoupon?.isFreeDelivery == true &&
        subtotal >= (appliedCoupon?.minOrderAmount ?? 0)) {
      return 0;
    }
    return restaurantDeliveryFee;
  }

  double get discount {
    final c = appliedCoupon;
    if (c == null || items.isEmpty) return 0;
    if (c.isFreeDelivery) {
      return subtotal >= c.minOrderAmount ? restaurantDeliveryFee : 0;
    }
    return c.calculateDiscount(subtotal, restaurantDeliveryFee);
  }

  double get tax => items.isEmpty ? 0 : subtotal * AppConstants.taxRate;

  double get packagingFee => items.isEmpty ? 0 : AppConstants.packagingFee;

  double get grandTotal {
    if (items.isEmpty) return 0;
    final couponDeduction =
        (appliedCoupon?.isFreeDelivery ?? false) ? 0.0 : discount;
    return (subtotal - couponDeduction + deliveryFee + tax + packagingFee)
        .clamp(0, double.infinity);
  }

  CartState copyWith({
    List<CartItemModel>? items,
    CouponModel? appliedCoupon,
    bool clearCoupon = false,
    double? restaurantDeliveryFee,
  }) {
    return CartState(
      items: items ?? this.items,
      appliedCoupon: clearCoupon ? null : (appliedCoupon ?? this.appliedCoupon),
      restaurantDeliveryFee:
          restaurantDeliveryFee ?? this.restaurantDeliveryFee,
    );
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>(
  (ref) => CartNotifier(ref.read(userRepositoryProvider), ref),
);

/// Manages cart items, restaurant conflict checks, coupons, and totals.
class CartNotifier extends StateNotifier<CartState> {
  final UserRepository _repo;
  final Ref _ref;

  CartNotifier(this._repo, this._ref)
      : super(CartState(items: _repo.loadCart()));

  bool hasRestaurantConflict(FoodItemModel item) {
    final activeId = state.activeRestaurantId;
    return activeId != null && activeId != item.restaurantId;
  }

  double _resolveDeliveryFee(String restaurantId) {
    final restaurants = _ref.read(catalogProvider).restaurants;
    final match = restaurants.where((r) => r.id == restaurantId);
    return match.isNotEmpty ? match.first.deliveryFee : 29;
  }

  Future<void> addItem({
    required FoodItemModel foodItem,
    int quantity = 1,
    FoodCustomizationOption? selectedSize,
    List<FoodAddOn> selectedAddOns = const [],
    String specialRequest = '',
    bool replaceExistingCart = false,
  }) async {
    var current = replaceExistingCart ? <CartItemModel>[] : List<CartItemModel>.from(state.items);

    final sizeName = selectedSize?.name ?? '';
    final addOnIds = selectedAddOns.map((a) => a.id).toList()..sort();

    final existingIdx = current.indexWhere((c) {
      final cAddOnIds = c.selectedAddOns.map((a) => a.id).toList()..sort();
      return c.foodItem.id == foodItem.id &&
          (c.selectedSize?.name ?? '') == sizeName &&
          cAddOnIds.join(',') == addOnIds.join(',');
    });

    if (existingIdx >= 0) {
      final existing = current[existingIdx];
      current[existingIdx] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      current.add(
        CartItemModel(
          cartItemId: 'ci_${const Uuid().v4().substring(0, 8)}',
          foodItem: foodItem,
          quantity: quantity,
          selectedSize: selectedSize,
          selectedAddOns: selectedAddOns,
          specialRequest: specialRequest,
        ),
      );
    }

    state = state.copyWith(
      items: current,
      clearCoupon: replaceExistingCart,
      restaurantDeliveryFee: _resolveDeliveryFee(foodItem.restaurantId),
    );
    await _repo.saveCart(current);
  }

  Future<void> updateQuantity(String cartItemId, int newQty) async {
    if (newQty <= 0) {
      await removeItem(cartItemId);
      return;
    }
    final updated = state.items
        .map((c) => c.cartItemId == cartItemId ? c.copyWith(quantity: newQty) : c)
        .toList();
    state = state.copyWith(items: updated);
    await _repo.saveCart(updated);
  }

  Future<void> decrementFood(String foodId) async {
    final idx = state.items.lastIndexWhere((c) => c.foodItem.id == foodId);
    if (idx < 0) return;
    final target = state.items[idx];
    await updateQuantity(target.cartItemId, target.quantity - 1);
  }

  int quantityForFood(String foodId) {
    return state.items
        .where((c) => c.foodItem.id == foodId)
        .fold(0, (sum, c) => sum + c.quantity);
  }

  Future<void> removeItem(String cartItemId) async {
    final updated =
        state.items.where((c) => c.cartItemId != cartItemId).toList();
    state = state.copyWith(
      items: updated,
      clearCoupon: updated.isEmpty,
    );
    await _repo.saveCart(updated);
  }

  Future<void> replaceWithOrderItems(List<CartItemModel> orderItems) async {
    if (orderItems.isEmpty) return;
    final cloned = orderItems
        .map(
          (e) => CartItemModel(
            cartItemId: 'ci_${const Uuid().v4().substring(0, 8)}',
            foodItem: e.foodItem,
            quantity: e.quantity,
            selectedSize: e.selectedSize,
            selectedAddOns: e.selectedAddOns,
            specialRequest: e.specialRequest,
          ),
        )
        .toList();
    state = state.copyWith(
      items: cloned,
      clearCoupon: true,
      restaurantDeliveryFee: _resolveDeliveryFee(cloned.first.foodItem.restaurantId),
    );
    await _repo.saveCart(cloned);
  }

  String? applyCoupon(CouponModel coupon) {
    if (!coupon.isActive) return 'This coupon is currently inactive.';
    if (state.subtotal < coupon.minOrderAmount) {
      return 'Minimum order ₹${coupon.minOrderAmount.toInt()} required.';
    }
    state = state.copyWith(appliedCoupon: coupon);
    return null;
  }

  void removeCoupon() {
    state = state.copyWith(clearCoupon: true);
  }

  Future<void> clearCart() async {
    state = const CartState();
    await _repo.saveCart([]);
  }
}
