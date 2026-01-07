import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/report_repo.dart';
import '../models/report_summary.dart';
import 'widgets/expense_pie.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late Future<ReportSummary> future;
  final money = NumberFormat.decimalPattern('vi_VN');

  late DateTime from;
  late DateTime to;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    from = DateTime(now.year, now.month, 1);
    to = DateTime(now.year, now.month + 1, 0);
    future = load();
  }

  String fmt(DateTime d) =>
      "${d.year.toString().padLeft(4, '0')}-"
      "${d.month.toString().padLeft(2, '0')}-"
      "${d.day.toString().padLeft(2, '0')}";

  Future<ReportSummary> load() {
    return ReportRepo().summary(from: fmt(from), to: fmt(to));
  }

  Future<void> pickRange() async {
    final pickedFrom = await showDatePicker(
      context: context,
      initialDate: from,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (pickedFrom == null) return;

    final pickedTo = await showDatePicker(
      context: context,
      initialDate: to,
      firstDate: pickedFrom,
      lastDate: DateTime(2100),
    );
    if (pickedTo == null) return;

    if (!mounted) return;
    setState(() {
      from = pickedFrom;
      to = pickedTo;
      future = load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Báo cáo"),
        actions: [
          IconButton(icon: const Icon(Icons.date_range), onPressed: pickRange),
        ],
      ),
      body: FutureBuilder<ReportSummary>(
        future: future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text("Lỗi: ${snap.error}"));
          }

          final r = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // SUMMARY
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _row(
                        "Tổng thu",
                        "+${money.format(r.totalIncome)}",
                        color: Colors.green,
                      ),
                      const SizedBox(height: 8),
                      _row(
                        "Tổng chi",
                        "-${money.format(r.totalExpense)}",
                        color: Colors.red,
                      ),
                      const Divider(height: 24),
                      _row(
                        "Số dư",
                        money.format(r.balance),
                        bold: true,
                        color: r.balance >= 0 ? Colors.green : Colors.red,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // PIE
              ExpensePie(items: r.expenseByCategory),

              const SizedBox(height: 24),
              Text("Chi tiết", style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),

              // DETAIL LIST
              ...r.expenseByCategory.map((e) {
                final isExpense = e.amount > 0; // expense summary luôn > 0
                final amountText = "-${money.format(e.amount)}";

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.red.withValues(alpha: 0.15),
                      child: Text(
                        e.icon ?? "•",
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                    title: Text(e.categoryName),
                    trailing: Text(
                      amountText,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.red, // ❌ CHI = ĐỎ (FIX Ở ĐÂY)
                      ),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String left, String right, {Color? color, bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(left),
        Text(
          right,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
