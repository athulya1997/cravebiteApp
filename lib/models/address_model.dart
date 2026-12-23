/// Delivery address saved by a customer.
class AddressModel {
  final String id;
  final String label; // Home, Work, Other
  final String fullAddress;
  final String landmark;
  final String city;
  final String pincode;
  final double latitude;
  final double longitude;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.label,
    required this.fullAddress,
    this.landmark = '',
    required this.city,
    required this.pincode,
    required this.latitude,
    required this.longitude,
    this.isDefault = false,
  });

  String get shortDisplay => '$label • $fullAddress';

  AddressModel copyWith({
    String? id,
    String? label,
    String? fullAddress,
    String? landmark,
    String? city,
    String? pincode,
    double? latitude,
    double? longitude,
    bool? isDefault,
  }) {
    return AddressModel(
      id: id ?? this.id,
      label: label ?? this.label,
      fullAddress: fullAddress ?? this.fullAddress,
      landmark: landmark ?? this.landmark,
      city: city ?? this.city,
      pincode: pincode ?? this.pincode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'fullAddress': fullAddress,
        'landmark': landmark,
        'city': city,
        'pincode': pincode,
        'latitude': latitude,
        'longitude': longitude,
        'isDefault': isDefault,
      };

  factory AddressModel.fromJson(Map<String, dynamic> json) => AddressModel(
        id: json['id']?.toString() ?? '',
        label: json['label']?.toString() ?? 'Home',
        fullAddress: json['fullAddress']?.toString() ?? '',
        landmark: json['landmark']?.toString() ?? '',
        city: json['city']?.toString() ?? '',
        pincode: json['pincode']?.toString() ?? '',
        latitude: (json['latitude'] as num?)?.toDouble() ?? 12.9716,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 77.5946,
        isDefault: json['isDefault'] as bool? ?? false,
      );
}
