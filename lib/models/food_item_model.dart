/// Size or portion customization option for a dish.
class FoodCustomizationOption {
  final String name;
  final double extraPrice;

  const FoodCustomizationOption({
    required this.name,
    this.extraPrice = 0,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'extraPrice': extraPrice,
      };

  factory FoodCustomizationOption.fromJson(Map<String, dynamic> json) => FoodCustomizationOption(
        name: json['name']?.toString() ?? 'Regular',
        extraPrice: (json['extraPrice'] as num?)?.toDouble() ?? 0,
      );
}

/// Optional extra add-on for a food item.
class FoodAddOn {
  final String id;
  final String name;
  final double price;

  const FoodAddOn({
    required this.id,
    required this.name,
    required this.price,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
      };

  factory FoodAddOn.fromJson(Map<String, dynamic> json) => FoodAddOn(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
      );
}

/// Dish item belonging to a restaurant menu.
class FoodItemModel {
  final String id;
  final String restaurantId;
  final String restaurantName;
  final String name;
  final String description;
  final String category;
  final double price;
  final double? originalPrice;
  final String imageUrl;
  final bool isVeg;
  final bool isBestSeller;
  final bool isRecommended;
  final bool isAvailable;
  final double rating;
  final int reviewCount;
  final int prepTimeMins;
  final int calories;
  final List<FoodCustomizationOption> sizes;
  final List<FoodAddOn> addOns;

  const FoodItemModel({
    required this.id,
    required this.restaurantId,
    required this.restaurantName,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    this.originalPrice,
    required this.imageUrl,
    this.isVeg = true,
    this.isBestSeller = false,
    this.isRecommended = false,
    this.isAvailable = true,
    this.rating = 4.4,
    this.reviewCount = 85,
    this.prepTimeMins = 20,
    this.calories = 350,
    this.sizes = const [],
    this.addOns = const [],
  });

  FoodItemModel copyWith({
    String? id,
    String? restaurantId,
    String? restaurantName,
    String? name,
    String? description,
    String? category,
    double? price,
    double? originalPrice,
    String? imageUrl,
    bool? isVeg,
    bool? isBestSeller,
    bool? isRecommended,
    bool? isAvailable,
    double? rating,
    int? reviewCount,
    int? prepTimeMins,
    int? calories,
    List<FoodCustomizationOption>? sizes,
    List<FoodAddOn>? addOns,
  }) {
    return FoodItemModel(
      id: id ?? this.id,
      restaurantId: restaurantId ?? this.restaurantId,
      restaurantName: restaurantName ?? this.restaurantName,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      imageUrl: imageUrl ?? this.imageUrl,
      isVeg: isVeg ?? this.isVeg,
      isBestSeller: isBestSeller ?? this.isBestSeller,
      isRecommended: isRecommended ?? this.isRecommended,
      isAvailable: isAvailable ?? this.isAvailable,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      prepTimeMins: prepTimeMins ?? this.prepTimeMins,
      calories: calories ?? this.calories,
      sizes: sizes ?? this.sizes,
      addOns: addOns ?? this.addOns,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'restaurantId': restaurantId,
        'restaurantName': restaurantName,
        'name': name,
        'description': description,
        'category': category,
        'price': price,
        'originalPrice': originalPrice,
        'imageUrl': imageUrl,
        'isVeg': isVeg,
        'isBestSeller': isBestSeller,
        'isRecommended': isRecommended,
        'isAvailable': isAvailable,
        'rating': rating,
        'reviewCount': reviewCount,
        'prepTimeMins': prepTimeMins,
        'calories': calories,
        'sizes': sizes.map((e) => e.toJson()).toList(),
        'addOns': addOns.map((e) => e.toJson()).toList(),
      };

  factory FoodItemModel.fromJson(Map<String, dynamic> json) => FoodItemModel(
        id: json['id']?.toString() ?? '',
        restaurantId: json['restaurantId']?.toString() ?? '',
        restaurantName: json['restaurantName']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
        category: json['category']?.toString() ?? 'Mains',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        originalPrice: (json['originalPrice'] as num?)?.toDouble(),
        imageUrl: json['imageUrl']?.toString() ?? '',
        isVeg: json['isVeg'] as bool? ?? true,
        isBestSeller: json['isBestSeller'] as bool? ?? false,
        isRecommended: json['isRecommended'] as bool? ?? false,
        isAvailable: json['isAvailable'] as bool? ?? true,
        rating: (json['rating'] as num?)?.toDouble() ?? 4.4,
        reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 50,
        prepTimeMins: (json['prepTimeMins'] as num?)?.toInt() ?? 20,
        calories: (json['calories'] as num?)?.toInt() ?? 350,
        sizes: (json['sizes'] as List<dynamic>?)
                ?.map((e) => FoodCustomizationOption.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList() ??
            const [],
        addOns: (json['addOns'] as List<dynamic>?)
                ?.map((e) => FoodAddOn.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList() ??
            const [],
      );
}
