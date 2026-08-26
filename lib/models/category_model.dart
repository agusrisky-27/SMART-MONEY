class Category {
  final int? id;
  final String name;
  final String type; // 'expense', 'income'
  final String iconName;
  final int colorValue;
  final bool isDefault;

  Category({
    this.id,
    required this.name,
    required this.type,
    required this.iconName,
    required this.colorValue,
    this.isDefault = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'icon_name': iconName,
      'color_value': colorValue,
      'is_default': isDefault ? 1 : 0,
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      iconName: map['icon_name'] ?? 'category',
      colorValue: map['color_value'] ?? 0xFF7C5FC9,
      isDefault: (map['is_default'] ?? 0) == 1,
    );
  }

  Category copyWith({
    int? id,
    String? name,
    String? type,
    String? iconName,
    int? colorValue,
    bool? isDefault,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      iconName: iconName ?? this.iconName,
      colorValue: colorValue ?? this.colorValue,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
