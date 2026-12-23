/// Assigned delivery rider metadata and live coordinates.
class DeliveryPartnerModel {
  final String id;
  final String name;
  final String phone;
  final String vehicleNumber;
  final double rating;
  final int completedDeliveries;
  final bool isAvailable;
  final double latitude;
  final double longitude;

  const DeliveryPartnerModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.vehicleNumber,
    this.rating = 4.8,
    this.completedDeliveries = 320,
    this.isAvailable = true,
    this.latitude = 12.9716,
    this.longitude = 77.5946,
  });

  DeliveryPartnerModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? vehicleNumber,
    double? rating,
    int? completedDeliveries,
    bool? isAvailable,
    double? latitude,
    double? longitude,
  }) {
    return DeliveryPartnerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      rating: rating ?? this.rating,
      completedDeliveries: completedDeliveries ?? this.completedDeliveries,
      isAvailable: isAvailable ?? this.isAvailable,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'vehicleNumber': vehicleNumber,
        'rating': rating,
        'completedDeliveries': completedDeliveries,
        'isAvailable': isAvailable,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory DeliveryPartnerModel.fromJson(Map<String, dynamic> json) => DeliveryPartnerModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? 'Rider',
        phone: json['phone']?.toString() ?? '',
        vehicleNumber: json['vehicleNumber']?.toString() ?? '',
        rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
        completedDeliveries: (json['completedDeliveries'] as num?)?.toInt() ?? 100,
        isAvailable: json['isAvailable'] as bool? ?? true,
        latitude: (json['latitude'] as num?)?.toDouble() ?? 12.9716,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 77.5946,
      );
}
