class Category {
  final int id;
  final int userId;
  final String name;
  final String type; // EXPENSE / INCOME
  final String? icon;
  final String? color;
  final bool isDefault;

  Category({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    this.icon,
    this.color,
    required this.isDefault,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: (json['id'] as num).toInt(),
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '') as String,
      type: (json['type'] ?? 'EXPENSE') as String,
      icon: json['icon'] as String?,
      color: json['color'] as String?,
      isDefault: (json['isDefault'] as bool?) ?? false,
    );
  }

  // ✅ ADD 2 HÀM NÀY để CategoryRepo gọi được
  Map<String, dynamic> toCreateJson() => {
    "name": name,
    "type": type,
    "icon": icon,
    "color": color,
    "isDefault": isDefault,
  };

  Map<String, dynamic> toUpdateJson() => {
    "name": name,
    "type": type,
    "icon": icon,
    "color": color,
  };
}
