import 'address_model.dart';
import 'cart_item_model.dart';
import 'delivery_partner_model.dart';

/// Lifecycle states of an order.
enum OrderStatus {
  confirmed,
  preparing,
  pickedUp,
  onTheWay,
  delivered,
  cancelled,
}

extension OrderStatusX on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.confirmed:
        return 'Order Confirmed';
      case OrderStatus.preparing:
        return 'Preparing Food';
      case OrderStatus.pickedUp:
        return 'Picked Up';
      case OrderStatus.onTheWay:
        return 'On the Way';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  bool get isActive =>
      this != OrderStatus.delivered && this != OrderStatus.cancelled;

  bool get canCancel =>
      this == OrderStatus.confirmed || this == OrderStatus.preparing;

  int get stepIndex {
    switch (this) {
      case OrderStatus.confirmed:
        return 0;
      case OrderStatus.preparing:
        return 1;
      case OrderStatus.pickedUp:
        return 2;
      case OrderStatus.onTheWay:
        return 3;
      case OrderStatus.delivered:
        return 4;
      case OrderStatus.cancelled:
        return -1;
    }
  }
}

/// Complete food delivery order record.
class OrderModel {
  final String id;
  final String userId;
  final String customerName;
  final String restaurantId;
  final String restaurantName;
  final String restaurantImage;
  final double restaurantLat;
  final double restaurantLng;
  final List<CartItemModel> items;
  final double subtotal;
  final double discount;
  final double deliveryFee;
  final double tax;
  final double packagingFee;
  final double grandTotal;
  final OrderStatus status;
  final AddressModel deliveryAddress;
  final String deliveryInstructions;
  final String contactPhone;
  final String paymentMethod;
  final String paymentStatus;
  final String? couponCode;
  final DeliveryPartnerModel? deliveryPartner;
  final DateTime createdAt;
  final int estimatedMinutes;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantImage,
    this.restaurantLat = 12.9784,
    this.restaurantLng = 77.6408,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
    required this.tax,
    required this.packagingFee,
    required this.grandTotal,
    required this.status,
    required this.deliveryAddress,
    this.deliveryInstructions = '',
    required this.contactPhone,
    required this.paymentMethod,
    required this.paymentStatus,
    this.couponCode,
    this.deliveryPartner,
    required this.createdAt,
    this.estimatedMinutes = 28,
  });

  OrderModel copyWith({
    String? id,
    String? userId,
    String? customerName,
    String? restaurantId,
    String? restaurantName,
    String? restaurantImage,
    double? restaurantLat,
    double? restaurantLng,
    List<CartItemModel>? items,
    double? subtotal,
    double? discount,
    double? deliveryFee,
    double? tax,
    double? packagingFee,
    double? grandTotal,
    OrderStatus? status,
    AddressModel? deliveryAddress,
    String? deliveryInstructions,
    String? contactPhone,
    String? paymentMethod,
    String? paymentStatus,
    String? couponCode,
    DeliveryPartnerModel? deliveryPartner,
    DateTime? createdAt,
    int? estimatedMinutes,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      customerName: customerName ?? this.customerName,
      restaurantId: restaurantId ?? this.restaurantId,
      restaurantName: restaurantName ?? this.restaurantName,
      restaurantImage: restaurantImage ?? this.restaurantImage,
      restaurantLat: restaurantLat ?? this.restaurantLat,
      restaurantLng: restaurantLng ?? this.restaurantLng,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      tax: tax ?? this.tax,
      packagingFee: packagingFee ?? this.packagingFee,
      grandTotal: grandTotal ?? this.grandTotal,
      status: status ?? this.status,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      deliveryInstructions: deliveryInstructions ?? this.deliveryInstructions,
      contactPhone: contactPhone ?? this.contactPhone,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      couponCode: couponCode ?? this.couponCode,
      deliveryPartner: deliveryPartner ?? this.deliveryPartner,
      createdAt: createdAt ?? this.createdAt,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'customerName': customerName,
        'restaurantId': restaurantId,
        'restaurantName': restaurantName,
        'restaurantImage': restaurantImage,
        'restaurantLat': restaurantLat,
        'restaurantLng': restaurantLng,
        'items': items.map((e) => e.toJson()).toList(),
        'subtotal': subtotal,
        'discount': discount,
        'deliveryFee': deliveryFee,
        'tax': tax,
        'packagingFee': packagingFee,
        'grandTotal': grandTotal,
        'status': status.name,
        'deliveryAddress': deliveryAddress.toJson(),
        'deliveryInstructions': deliveryInstructions,
        'contactPhone': contactPhone,
        'paymentMethod': paymentMethod,
        'paymentStatus': paymentStatus,
        'couponCode': couponCode,
        'deliveryPartner': deliveryPartner?.toJson(),
        'createdAt': createdAt.toIso8601String(),
        'estimatedMinutes': estimatedMinutes,
      };

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final statusName = json['status']?.toString() ?? 'confirmed';
    final status = OrderStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => OrderStatus.confirmed,
    );
    return OrderModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? 'Customer',
      restaurantId: json['restaurantId']?.toString() ?? '',
      restaurantName: json['restaurantName']?.toString() ?? '',
      restaurantImage: json['restaurantImage']?.toString() ?? '',
      restaurantLat: (json['restaurantLat'] as num?)?.toDouble() ?? 12.9784,
      restaurantLng: (json['restaurantLng'] as num?)?.toDouble() ?? 77.6408,
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => CartItemModel.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          const [],
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0,
      tax: (json['tax'] as num?)?.toDouble() ?? 0,
      packagingFee: (json['packagingFee'] as num?)?.toDouble() ?? 15,
      grandTotal: (json['grandTotal'] as num?)?.toDouble() ?? 0,
      status: status,
      deliveryAddress: AddressModel.fromJson(
        Map<String, dynamic>.from(json['deliveryAddress'] as Map),
      ),
      deliveryInstructions: json['deliveryInstructions']?.toString() ?? '',
      contactPhone: json['contactPhone']?.toString() ?? '',
      paymentMethod: json['paymentMethod']?.toString() ?? 'UPI',
      paymentStatus: json['paymentStatus']?.toString() ?? 'Paid',
      couponCode: json['couponCode']?.toString(),
      deliveryPartner: json['deliveryPartner'] != null
          ? DeliveryPartnerModel.fromJson(
              Map<String, dynamic>.from(json['deliveryPartner'] as Map),
            )
          : null,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      estimatedMinutes: (json['estimatedMinutes'] as num?)?.toInt() ?? 28,
    );
  }
}
