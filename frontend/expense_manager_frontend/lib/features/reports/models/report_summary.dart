class ExpenseByCategory {
  final int categoryId;
  final String categoryName;
  final String? icon;
  final String? color;
  final double amount;

  ExpenseByCategory({
    required this.categoryId,
    required this.categoryName,
    required this.icon,
    required this.color,
    required this.amount,
  });

  factory ExpenseByCategory.fromJson(Map<String, dynamic> j) =>
      ExpenseByCategory(
        categoryId: (j["categoryId"] as num).toInt(),
        categoryName: (j["categoryName"] ?? "").toString(),
        icon: j["icon"]?.toString(),
        color: j["color"]?.toString(),
        amount: (j["amount"] as num).toDouble(),
      );
}

class ReportSummary {
  final String from;
  final String to;
  final double totalIncome;
  final double totalExpense;
  final double balance;
  final List<ExpenseByCategory> expenseByCategory;

  ReportSummary({
    required this.from,
    required this.to,
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
    required this.expenseByCategory,
  });

  factory ReportSummary.fromJson(Map<String, dynamic> j) => ReportSummary(
    from: (j["from"] ?? "").toString(),
    to: (j["to"] ?? "").toString(),
    totalIncome: (j["totalIncome"] as num).toDouble(),
    totalExpense: (j["totalExpense"] as num).toDouble(),
    balance: (j["balance"] as num).toDouble(),
    expenseByCategory: (j["expenseByCategory"] as List? ?? [])
        .map((e) => ExpenseByCategory.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
}
