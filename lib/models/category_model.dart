class CategoryModel {
  final int id;
  final String name;
  final String emoji;
  final bool isActive;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.emoji,
    required this.isActive,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: int.tryParse(map['id'].toString()) ?? 0,
      name: (map['name'] ?? '').toString(),
      emoji: (map['emoji'] ?? '').toString(),
      isActive: map['is_active'].toString() == '1' ||
          map['is_active'].toString().toLowerCase() == 'true',
    );
  }
}