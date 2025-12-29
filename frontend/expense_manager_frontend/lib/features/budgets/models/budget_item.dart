class BudgetItem {
  final int id;
  final String? period;
  final String? monthStart;

  final double amount;
  final bool isActive;

  final BudgetCategory? category; // null = Tổng chi
  final bool isTotal;

  final double spent;
  final double remaining;
  final double percent; // 0..100
  final bool exceeded;

  BudgetItem({
    required this.id,
    required this.period,
    required this.monthStart,
    required this.amount,
    required this.isActive,
    required this.category,
    required this.isTotal,
    required this.spent,
    required this.remaining,
    required this.percent,
    required this.exceeded,
  });

  static double _d(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
  }

  static int _i(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  static bool _b(dynamic v, {bool def = false}) {
    if (v == null) return def;
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) {
      final s = v.toLowerCase();
      return s == "true" || s == "1" || s == "yes";
    }
    return def;
  }

  factory BudgetItem.fromJson(Map<String, dynamic> json) {
    final catRaw = json['category'];
    BudgetCategory? cat;
    if (catRaw is Map) {
      cat = BudgetCategory.fromJson(Map<String, dynamic>.from(catRaw));
    }

    return BudgetItem(
      id: _i(json['id']),
      period: json['period']?.toString(),
      monthStart: json['monthStart']?.toString(),

      amount: _d(json['amount']),
      isActive: _b(json['isActive'], def: true),

      category: cat,
      isTotal: _b(json['isTotal'], def: cat == null),

      spent: _d(json['spent']),
      remaining: _d(json['remaining']),
      percent: _d(json['percent']),
      exceeded: _b(json['exceeded']),
    );
  }
}

class BudgetCategory {
  final int id;
  final String name;
  final String? icon;
  final String? color;
  final String? type;

  BudgetCategory({
    required this.id,
    required this.name,
    this.icon,
    this.color,
    this.type,
  });

  static int _i(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  factory BudgetCategory.fromJson(Map<String, dynamic> json) {
    return BudgetCategory(
      id: _i(json['id']),
      name: (json['name'] ?? '').toString(),
      icon: json['icon']?.toString(),
      color: json['color']?.toString(),
      type: json['type']?.toString(),
    );
  }
}
