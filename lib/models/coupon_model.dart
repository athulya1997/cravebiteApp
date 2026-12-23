/// Promotional coupon code for cart discounts.
class CouponModel {
  final String id;
  final String code;
  final String title;
  final String description;
  final double discountPercent;
  final double maxDiscount;
  final double minOrderAmount;
  final bool isFreeDelivery;
  final bool isActive;
  final DateTime expiresAt;

  const CouponModel({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.discountPercent,
    required this.maxDiscount,
    required this.minOrderAmount,
    this.isFreeDelivery = false,
    this.isActive = true,
    required this.expiresAt,
  });

  double calculateDiscount(double subtotal, double deliveryFee) {
    if (!isActive || subtotal < minOrderAmount) return 0;
    if (isFreeDelivery) return deliveryFee;
    final raw = subtotal * (discountPercent / 100);
    return raw > maxDiscount ? maxDiscount : raw;
  }

  CouponModel copyWith({
    String? id,
    String? code,
    String? title,
    String? description,
    double? discountPercent,
    double? maxDiscount,
    double? minOrderAmount,
    bool? isFreeDelivery,
    bool? isActive,
    DateTime? expiresAt,
  }) {
    return CouponModel(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      description: description ?? this.description,
      discountPercent: discountPercent ?? this.discountPercent,
      maxDiscount: maxDiscount ?? this.maxDiscount,
      minOrderAmount: minOrderAmount ?? this.minOrderAmount,
      isFreeDelivery: isFreeDelivery ?? this.isFreeDelivery,
      isActive: isActive ?? this.isActive,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'title': title,
        'description': description,
        'discountPercent': discountPercent,
        'maxDiscount': maxDiscount,
        'minOrderAmount': minOrderAmount,
        'isFreeDelivery': isFreeDelivery,
        'isActive': isActive,
        'expiresAt': expiresAt.toIso8601String(),
      };

  factory CouponModel.fromJson(Map<String, dynamic> json) => CouponModel(
        id: json['id']?.toString() ?? '',
        code: json['code']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
        discountPercent: (json['discountPercent'] as num?)?.toDouble() ?? 0,
        maxDiscount: (json['maxDiscount'] as num?)?.toDouble() ?? 100,
        minOrderAmount: (json['minOrderAmount'] as num?)?.toDouble() ?? 0,
        isFreeDelivery: json['isFreeDelivery'] as bool? ?? false,
        isActive: json['isActive'] as bool? ?? true,
        expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? '') ??
            DateTime.now().add(const Duration(days: 30)),
      );
}
