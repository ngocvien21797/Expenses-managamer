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
      "${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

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

    if (!mounted) return;
    final pickedTo = await showDatePicker(
      context: context,
      initialDate: to,
      firstDate: pickedFrom,
      lastDate: DateTime(2100),
    );
    if (pickedTo == null) return;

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
          IconButton(onPressed: pickRange, icon: const Icon(Icons.date_range)),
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
              Text(
                "Từ ${r.from} đến ${r.to}",
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _row("Tổng thu", "+${money.format(r.totalIncome)}"),
                      const SizedBox(height: 6),
                      _row("Tổng chi", "-${money.format(r.totalExpense)}"),
                      const Divider(height: 24),
                      _row("Số dư", money.format(r.balance)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
              Text(
                "Chi theo danh mục",
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),

              // ✅ thêm pie chart ở đây
              const SizedBox(height: 16),
              ExpensePie(items: r.expenseByCategory),
              const SizedBox(height: 16),

              ...r.expenseByCategory.map(
                (e) => ListTile(
                  leading: Text(
                    e.icon ?? "•",
                    style: const TextStyle(fontSize: 20),
                  ),
                  title: Text(e.categoryName),
                  trailing: Text("-${money.format(e.amount)}"),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String left, String right) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(left),
        Text(right, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
