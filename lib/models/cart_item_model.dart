import 'food_item_model.dart';

/// Selected item inside the shopping cart with customizations and quantity.
class CartItemModel {
  final String cartItemId;
  final FoodItemModel foodItem;
  final int quantity;
  final FoodCustomizationOption? selectedSize;
  final List<FoodAddOn> selectedAddOns;
  final String specialRequest;

  const CartItemModel({
    required this.cartItemId,
    required this.foodItem,
    required this.quantity,
    this.selectedSize,
    this.selectedAddOns = const [],
    this.specialRequest = '',
  });

  double get unitPrice {
    final sizeExtra = selectedSize?.extraPrice ?? 0;
    final addOnsTotal = selectedAddOns.fold<double>(0, (sum, a) => sum + a.price);
    return foodItem.price + sizeExtra + addOnsTotal;
  }

  double get totalPrice => unitPrice * quantity;

  String get customizationSummary {
    final parts = <String>[];
    if (selectedSize != null) parts.add(selectedSize!.name);
    if (selectedAddOns.isNotEmpty) {
      parts.addAll(selectedAddOns.map((a) => '+ ${a.name}'));
    }
    return parts.join(' • ');
  }

  CartItemModel copyWith({
    String? cartItemId,
    FoodItemModel? foodItem,
    int? quantity,
    FoodCustomizationOption? selectedSize,
    List<FoodAddOn>? selectedAddOns,
    String? specialRequest,
  }) {
    return CartItemModel(
      cartItemId: cartItemId ?? this.cartItemId,
      foodItem: foodItem ?? this.foodItem,
      quantity: quantity ?? this.quantity,
      selectedSize: selectedSize ?? this.selectedSize,
      selectedAddOns: selectedAddOns ?? this.selectedAddOns,
      specialRequest: specialRequest ?? this.specialRequest,
    );
  }

  Map<String, dynamic> toJson() => {
        'cartItemId': cartItemId,
        'foodItem': foodItem.toJson(),
        'quantity': quantity,
        'selectedSize': selectedSize?.toJson(),
        'selectedAddOns': selectedAddOns.map((e) => e.toJson()).toList(),
        'specialRequest': specialRequest,
      };

  factory CartItemModel.fromJson(Map<String, dynamic> json) => CartItemModel(
        cartItemId: json['cartItemId']?.toString() ?? '',
        foodItem: FoodItemModel.fromJson(Map<String, dynamic>.from(json['foodItem'] as Map)),
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        selectedSize: json['selectedSize'] != null
            ? FoodCustomizationOption.fromJson(Map<String, dynamic>.from(json['selectedSize'] as Map))
            : null,
        selectedAddOns: (json['selectedAddOns'] as List<dynamic>?)
                ?.map((e) => FoodAddOn.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList() ??
            const [],
        specialRequest: json['specialRequest']?.toString() ?? '',
      );
}
