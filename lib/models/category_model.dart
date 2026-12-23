/// Food cuisine/category metadata.
class CategoryModel {
  final String id;
  final String name;
  final String imageUrl;
  final String emoji;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.emoji,
  });

  CategoryModel copyWith({
    String? id,
    String? name,
    String? imageUrl,
    String? emoji,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      emoji: emoji ?? this.emoji,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'imageUrl': imageUrl,
        'emoji': emoji,
      };

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        imageUrl: json['imageUrl']?.toString() ?? '',
        emoji: json['emoji']?.toString() ?? '🍽️',
      );
}
