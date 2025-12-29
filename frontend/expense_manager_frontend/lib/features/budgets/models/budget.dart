import '../../categories/models/category.dart';

class Budget {
  final int id;
  final String period; // MONTH
  final DateTime monthStart;
  final double amount;
  final bool isActive;

  final Category? category; // null = ngân sách tổng
  final double spent;
  final double remaining;
  final double percent;
  final bool exceeded;

  Budget({
    required this.id,
    required this.period,
    required this.monthStart,
    required this.amount,
    required this.isActive,
    required this.category,
    required this.spent,
    required this.remaining,
    required this.percent,
    required this.exceeded,
  });

  factory Budget.fromJson(Map<String, dynamic> j) {
    return Budget(
      id: j['id'],
      period: j['period'],
      monthStart: DateTime.parse(j['monthStart']),
      amount: (j['amount'] as num).toDouble(),
      isActive: (j['isActive'] ?? true) == true,
      category: j['category'] == null ? null : Category.fromJson(j['category']),
      spent: (j['spent'] as num).toDouble(),
      remaining: (j['remaining'] as num).toDouble(),
      percent: (j['percent'] as num).toDouble(),
      exceeded: (j['exceeded'] ?? false) == true,
    );
  }
}
