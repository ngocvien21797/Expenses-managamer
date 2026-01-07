import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/transaction_repo.dart';
import '../models/transaction.dart';
import 'tx_add_screen.dart';
import 'tx_edit_screen.dart';

class TxListScreen extends StatefulWidget {
  const TxListScreen({super.key});

  @override
  State<TxListScreen> createState() => _TxListScreenState();
}

class _TxListScreenState extends State<TxListScreen> {
  late Future<List<TransactionItem>> future;

  /// filter: ALL | EXPENSE | INCOME
  String filterType = "ALL";

  final dateFmt = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    future = load();
  }

  Future<List<TransactionItem>> load() async {
    final page = await TransactionRepo().list(page: 0, size: 50);
    return page.content;
  }

  void reload() {
    setState(() {
      future = load();
    });
  }

  Color _hexToColor(String? hex) {
    if (hex == null || hex.isEmpty) return Colors.grey.shade300;
    var h = hex.replaceAll('#', '');
    if (h.length == 6) h = 'FF$h';
    final v = int.tryParse(h, radix: 16);
    if (v == null) return Colors.grey.shade300;
    return Color(v);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Giao dịch"),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) => setState(() => filterType = v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: "ALL", child: Text("Tất cả")),
              PopupMenuItem(value: "EXPENSE", child: Text("Chi tiêu")),
              PopupMenuItem(value: "INCOME", child: Text("Thu nhập")),
            ],
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: FutureBuilder<List<TransactionItem>>(
        future: future,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var items = snap.data!;

          // áp dụng filter
          if (filterType != "ALL") {
            items = items.where((e) => e.type == filterType).toList();
          }

          if (items.isEmpty) {
            return const Center(child: Text("Chưa có giao dịch"));
          }

          return RefreshIndicator(
            onRefresh: () async => reload(),
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final t = items[i];
                final isExpense = t.type == "EXPENSE";
                final sign = isExpense ? "-" : "+";
                final categoryColor = _hexToColor(t.category.color);

                return Card(
                  child: ListTile(
                    onTap: () async {
                      final ok = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(builder: (_) => TxEditScreen(tx: t)),
                      );
                      if (ok == true && mounted) reload();
                    },
                    leading: CircleAvatar(
                      backgroundColor: categoryColor.withValues(alpha: 0.2),
                      child: Text(
                        t.category.icon ?? "💸",
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                    title: Text(t.category.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if ((t.note ?? "").isNotEmpty) Text(t.note!),
                        Text(
                          dateFmt.format(t.occurredAt),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    trailing: Text(
                      "$sign${t.amount.toStringAsFixed(0)}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: categoryColor,
                      ),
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
            MaterialPageRoute(builder: (_) => const TxAddScreen()),
          );
          if (ok == true && mounted) reload();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
