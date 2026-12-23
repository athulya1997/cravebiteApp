/// Restaurant listing and storefront details.
class RestaurantModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String bannerUrl;
  final List<String> cuisines;
  final double rating;
  final int reviewCount;
  final int deliveryTimeMins;
  final double deliveryFee;
  final double distanceKm;
  final String address;
  final double latitude;
  final double longitude;
  final bool isOpen;
  final bool isPureVeg;
  final bool isFeatured;
  final String offerText;
  final double costForTwo;

  const RestaurantModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.bannerUrl,
    required this.cuisines,
    required this.rating,
    required this.reviewCount,
    required this.deliveryTimeMins,
    required this.deliveryFee,
    required this.distanceKm,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.isOpen = true,
    this.isPureVeg = false,
    this.isFeatured = false,
    this.offerText = '',
    this.costForTwo = 500,
  });

  RestaurantModel copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    String? bannerUrl,
    List<String>? cuisines,
    double? rating,
    int? reviewCount,
    int? deliveryTimeMins,
    double? deliveryFee,
    double? distanceKm,
    String? address,
    double? latitude,
    double? longitude,
    bool? isOpen,
    bool? isPureVeg,
    bool? isFeatured,
    String? offerText,
    double? costForTwo,
  }) {
    return RestaurantModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      cuisines: cuisines ?? this.cuisines,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      deliveryTimeMins: deliveryTimeMins ?? this.deliveryTimeMins,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      distanceKm: distanceKm ?? this.distanceKm,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isOpen: isOpen ?? this.isOpen,
      isPureVeg: isPureVeg ?? this.isPureVeg,
      isFeatured: isFeatured ?? this.isFeatured,
      offerText: offerText ?? this.offerText,
      costForTwo: costForTwo ?? this.costForTwo,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'imageUrl': imageUrl,
        'bannerUrl': bannerUrl,
        'cuisines': cuisines,
        'rating': rating,
        'reviewCount': reviewCount,
        'deliveryTimeMins': deliveryTimeMins,
        'deliveryFee': deliveryFee,
        'distanceKm': distanceKm,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'isOpen': isOpen,
        'isPureVeg': isPureVeg,
        'isFeatured': isFeatured,
        'offerText': offerText,
        'costForTwo': costForTwo,
      };

  factory RestaurantModel.fromJson(Map<String, dynamic> json) => RestaurantModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
        imageUrl: json['imageUrl']?.toString() ?? '',
        bannerUrl: json['bannerUrl']?.toString() ?? '',
        cuisines: (json['cuisines'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
        rating: (json['rating'] as num?)?.toDouble() ?? 4.2,
        reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 100,
        deliveryTimeMins: (json['deliveryTimeMins'] as num?)?.toInt() ?? 30,
        deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 29,
        distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 2.4,
        address: json['address']?.toString() ?? '',
        latitude: (json['latitude'] as num?)?.toDouble() ?? 12.9716,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 77.5946,
        isOpen: json['isOpen'] as bool? ?? true,
        isPureVeg: json['isPureVeg'] as bool? ?? false,
        isFeatured: json['isFeatured'] as bool? ?? false,
        offerText: json['offerText']?.toString() ?? '',
        costForTwo: (json['costForTwo'] as num?)?.toDouble() ?? 500,
      );
}
