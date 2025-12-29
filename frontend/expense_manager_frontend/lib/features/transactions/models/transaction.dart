import '../../categories/models/category.dart';

class TransactionItem {
  final int id;
  final double amount;
  final String type;
  final String? note;
  final DateTime occurredAt;
  final Category category;

  TransactionItem({
    required this.id,
    required this.amount,
    required this.type,
    required this.note,
    required this.occurredAt,
    required this.category,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> j) => TransactionItem(
    id: (j["id"] as num).toInt(),
    amount: (j["amount"] as num).toDouble(),
    type: (j["type"] ?? "").toString(),
    note: j["note"]?.toString(),
    occurredAt: DateTime.parse(j["occurredAt"]),
    category: Category.fromJson(Map<String, dynamic>.from(j["category"])),
  );
}
