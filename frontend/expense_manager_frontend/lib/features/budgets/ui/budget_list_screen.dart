import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/errors/app_exception.dart';
import '../data/budget_repo.dart';
import '../models/budget_item.dart';
import 'budget_add_screen.dart';

class BudgetListScreen extends StatefulWidget {
  const BudgetListScreen({super.key});

  @override
  State<BudgetListScreen> createState() => _BudgetListScreenState();
}

class _BudgetListScreenState extends State<BudgetListScreen> {
  final money = NumberFormat.decimalPattern('vi_VN');
  late DateTime month;
  late Future<List<BudgetItem>> future;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    month = DateTime(now.year, now.month, 1);
    future = load();
  }

  String apiMonth() =>
      "${month.year.toString().padLeft(4, '0')}-"
      "${month.month.toString().padLeft(2, '0')}-01";

  Future<List<BudgetItem>> load() => BudgetRepo().list(month: apiMonth());

  void reload() {
    setState(() {
      future = load(); // ✅ gọi lại API
    });
  }

  Future<void> pickMonth() async {
    final d = await showDatePicker(
      context: context,
      initialDate: month,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: "Chọn tháng",
    );
    if (d == null) return;

    setState(() {
      month = DateTime(d.year, d.month, 1);
      future = load();
    });
  }

  Future<void> deleteBudget(int id, String name) async {
    final ok =
        await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Xoá ngân sách"),
            content: Text("Xoá ngân sách: $name ?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Huỷ"),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Xoá"),
              ),
            ],
          ),
        ) ??
        false;

    if (!ok) return;

    try {
      await BudgetRepo().delete(id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Đã xoá ngân sách")));
      reload();
    } catch (e) {
      final msg = (e is AppException) ? e.message : e.toString();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Lỗi: $msg")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleMonth = "${month.month}/${month.year}";

    return Scaffold(
      appBar: AppBar(
        title: Text("Ngân sách • $titleMonth"),
        actions: [
          IconButton(onPressed: pickMonth, icon: const Icon(Icons.date_range)),
        ],
      ),
      body: FutureBuilder<List<BudgetItem>>(
        future: future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snap.data ?? [];
          if (items.isEmpty) {
            return const Center(child: Text("Chưa có ngân sách"));
          }

          return RefreshIndicator(
            onRefresh: () async => reload(),
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final b = items[i];
                final name = b.category?.name ?? "Tổng chi";
                final icon = b.category?.icon ?? "💰";
                final progress = (b.percent / 100).clamp(0.0, 1.0);
                final warn = b.exceeded;

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(icon, style: const TextStyle(fontSize: 20)),
                            const SizedBox(width: 8),
                            Expanded(child: Text(name)),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => deleteBudget(b.id, name),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: progress,
                          color: warn ? Colors.red : null,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Đã chi: ${money.format(b.spent)} / ${money.format(b.amount)}"
                          "${warn ? " • VƯỢT NGÂN SÁCH" : ""}",
                          style: TextStyle(color: warn ? Colors.red : null),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final ok = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => BudgetAddScreen(month: month)),
          );
          if (ok == true && mounted) reload();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
