/// Home promotional banner carousel item.
class OfferBannerModel {
  final String id;
  final String title;
  final String subtitle;
  final String badgeText;
  final String couponCode;
  final String imageUrl;
  final int gradientStartHex;
  final int gradientEndHex;
  final bool isActive;

  const OfferBannerModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.couponCode,
    required this.imageUrl,
    this.gradientStartHex = 0xFFFF6B00,
    this.gradientEndHex = 0xFFE23744,
    this.isActive = true,
  });

  OfferBannerModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? badgeText,
    String? couponCode,
    String? imageUrl,
    int? gradientStartHex,
    int? gradientEndHex,
    bool? isActive,
  }) {
    return OfferBannerModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      badgeText: badgeText ?? this.badgeText,
      couponCode: couponCode ?? this.couponCode,
      imageUrl: imageUrl ?? this.imageUrl,
      gradientStartHex: gradientStartHex ?? this.gradientStartHex,
      gradientEndHex: gradientEndHex ?? this.gradientEndHex,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'badgeText': badgeText,
        'couponCode': couponCode,
        'imageUrl': imageUrl,
        'gradientStartHex': gradientStartHex,
        'gradientEndHex': gradientEndHex,
        'isActive': isActive,
      };

  factory OfferBannerModel.fromJson(Map<String, dynamic> json) => OfferBannerModel(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        subtitle: json['subtitle']?.toString() ?? '',
        badgeText: json['badgeText']?.toString() ?? 'OFFER',
        couponCode: json['couponCode']?.toString() ?? '',
        imageUrl: json['imageUrl']?.toString() ?? '',
        gradientStartHex: (json['gradientStartHex'] as num?)?.toInt() ?? 0xFFFF6B00,
        gradientEndHex: (json['gradientEndHex'] as num?)?.toInt() ?? 0xFFE23744,
        isActive: json['isActive'] as bool? ?? true,
      );
}
