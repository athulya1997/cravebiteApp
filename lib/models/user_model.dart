import 'address_model.dart';

/// Application user profile supporting both customer and admin roles.
class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String photoUrl;
  final String referralCode;
  final int rewardPoints;
  final bool isAdmin;
  final List<AddressModel> addresses;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.photoUrl = '',
    required this.referralCode,
    this.rewardPoints = 150,
    this.isAdmin = false,
    this.addresses = const [],
    required this.createdAt,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? photoUrl,
    String? referralCode,
    int? rewardPoints,
    bool? isAdmin,
    List<AddressModel>? addresses,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      referralCode: referralCode ?? this.referralCode,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      isAdmin: isAdmin ?? this.isAdmin,
      addresses: addresses ?? this.addresses,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'photoUrl': photoUrl,
        'referralCode': referralCode,
        'rewardPoints': rewardPoints,
        'isAdmin': isAdmin,
        'addresses': addresses.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? 'Foodie',
        email: json['email']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        photoUrl: json['photoUrl']?.toString() ?? '',
        referralCode: json['referralCode']?.toString() ?? 'CRAVE150',
        rewardPoints: (json['rewardPoints'] as num?)?.toInt() ?? 0,
        isAdmin: json['isAdmin'] as bool? ?? false,
        addresses: (json['addresses'] as List<dynamic>?)
                ?.map((e) => AddressModel.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList() ??
            const [],
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      );
}
